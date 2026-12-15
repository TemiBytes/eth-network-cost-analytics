{% macro pr_schema_cleanup(age_in_days=2, dry_run=true) %}

    {# Safety guard 1: correct target #}

    {% if target.name != 'ci' %}
        {{ exceptions.raise_compiler_error(
            "Cleanup is restricted to the CI target."
        ) }}
    {% endif %}


    {# Safety guard 2: correct database #}

    {% if target.database | upper != 'ANALYTICS_CI' %}
        {{ exceptions.raise_compiler_error(
            "Cleanup is restricted to ANALYTICS_CI."
        ) }}
    {% endif %}


    {# Safety guard 3: correct role #}

    {% if target.role | upper != 'CI_TRANSFORMER' %}
        {{ exceptions.raise_compiler_error(
            "Cleanup requires CI_TRANSFORMER."
        ) }}
    {% endif %}


    {# Safety guard 4: minimum retention #}

    {% if age_in_days is not integer or age_in_days < 2 %}
        {{ exceptions.raise_compiler_error(
            "age_in_days must be an integer of at least 2."
        ) }}
    {% endif %}


    {# Safety guard 5: valid dry_run value #}

    {% if dry_run is not boolean %}
        {{ exceptions.raise_compiler_error(
            "dry_run must be a boolean."
        ) }}
    {% endif %}


    {% set cleanup_query %}

        select schema_name

        from analytics_ci.information_schema.schemata

        where regexp_like(
            schema_name,
            'PR_[0-9]+_[0-9]+_[0-9]+(_(STAGING|INTERMEDIATE|MARTS|SEEDS|SNAPSHOTS))?(_DBT_TEST__AUDIT)?'
        )

        and schema_owner = 'CI_TRANSFORMER'

        and created < dateadd(
            day,
            -{{ age_in_days }},
            current_timestamp()
        )

        order by schema_name

    {% endset %}


    {% if execute %}

        {% set schemas = run_query(cleanup_query) %}

        {% for row in schemas.rows %}

            {% set schema_name = row[0] %}

            {% set schema_relation =
                'ANALYTICS_CI.' ~ adapter.quote(schema_name)
            %}

            {% if dry_run %}

                {{ log(
                    "DRY RUN: Would drop " ~ schema_relation,
                    info=true
                ) }}

            {% else %}

                {% set drop_query %}

                    drop schema if exists
                    {{ schema_relation }} cascade

                {% endset %}

                {% do run_query(drop_query) %}

                {{ log(
                    "Dropped " ~ schema_relation,
                    info=true
                ) }}

            {% endif %}

        {% endfor %}

        {{ log(
            "Eligible schemas: " ~ (schemas.rows | length),
            info=true
        ) }}

    {% endif %}

{% endmacro %}