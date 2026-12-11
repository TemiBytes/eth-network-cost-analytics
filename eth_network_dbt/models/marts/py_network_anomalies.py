from snowflake.snowpark import functions as F
from snowflake.snowpark.window import Window


def model(dbt, session):

    dbt.config(
        materialized="table",
        tags=["python", "anomaly_detection"],
    )

    # Read the contracted version 2 daily mart.
    daily = dbt.ref("mart_network_daily", version=2)

    daily = daily.select(
        "block_date",
        "total_transactions"
    )

    # Previous seven observations, excluding today.
    historical_window = (
        Window.order_by("block_date")
        .rows_between(-7, -1)
    )

    statistics = (
        daily
        .with_column(
            "baseline_days",
            F.count("total_transactions").over(
                historical_window
            )
        )
        .with_column(
            "rolling_avg_transactions",
            F.avg("total_transactions").over(
                historical_window
            )
        )
        .with_column(
            "rolling_stddev_transactions",
            F.stddev_samp("total_transactions").over(
                historical_window
            )
        )
    )

    # Calculate a Z-score only with a valid baseline.
    scored = statistics.with_column(
        "transaction_z_score",
        F.when(
            (F.col("baseline_days") == 7)
            & (F.col("rolling_stddev_transactions") > 0),
            (
                F.col("total_transactions")
                - F.col("rolling_avg_transactions")
            ) / F.col("rolling_stddev_transactions")
        ).otherwise(F.lit(None).cast("double"))
    )

    # Classify the day's transaction activity.
    classified = scored.with_column(
        "anomaly_type",
        F.when(
            F.col("transaction_z_score").is_null(),
            F.lit("insufficient_baseline")
        )
        .when(
            F.col("transaction_z_score") >= 3,
            F.lit("high")
        )
        .when(
            F.col("transaction_z_score") <= -3,
            F.lit("low")
        )
        .otherwise(F.lit("normal"))
    )

    final = classified.with_column(
        "is_anomaly",
        F.when(
            F.col("transaction_z_score").is_null(),
            F.lit(None).cast("boolean")
        )
        .otherwise(
            F.abs(F.col("transaction_z_score")) >= 3
        )
    )

    return final