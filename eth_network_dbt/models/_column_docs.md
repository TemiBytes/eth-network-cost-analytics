<!--
Shared column descriptions. Reference from any yml file with:
  description: "{{ doc('<name>') }}"
Model-specific detail can be appended after the call:
  description: "{{ doc('block_number') }} Primary key."
Doc names match column names, except where one column name means
different things in different models (nonce, gas_limit).
-->

<!-- ===================== Identifiers and time ===================== -->

{% docs transaction_hash %}
Unique hash of the transaction (the raw `hash` field).
{% enddocs %}

{% docs block_number %}
Sequential height of the block in the chain.
{% enddocs %}

{% docs block_hash %}
Keccak-256 hash of the block header. Uniquely identifies the block.
{% enddocs %}

{% docs transaction_index %}
Position of the transaction within its block, starting at 0.
Together with block_number, it gives the order transactions ran in.
{% enddocs %}

{% docs block_timestamp %}
UTC time at which the block was produced (timestamp_ntz).
{% enddocs %}

{% docs block_date %}
UTC calendar date of the block, derived from block_timestamp.
This is the event date used for all daily aggregations.
{% enddocs %}

{% docs partition_date %}
Date of the raw `date=` file partition the row was loaded from.
Kept for lineage and reconciliation only. It should match block_date.
{% enddocs %}

<!-- ===================== Addresses ===================== -->

{% docs from_address %}
Address that signed and sent the transaction. This address pays the fee.
{% enddocs %}

{% docs to_address %}
Address the transaction was sent to. This is a wallet or a contract.
Null when the transaction creates a new contract.
{% enddocs %}

{% docs receipt_contract_address %}
Address of the contract this transaction created. Null for all
transactions that do not create a contract.
{% enddocs %}

{% docs fee_recipient_address %}
Address that received the block's priority fees (the `miner`
field in the raw data). Pre-Merge this was the miner; post-Merge
it is the fee recipient set by the validator.
{% enddocs %}

{% docs contract_address %}
Ethereum contract address from the raw address field.
Together with block_number, it uniquely identifies
a consolidated contract observation.
{% enddocs %}

<!-- ===================== Classification and status ===================== -->

{% docs transaction_type %}
Transaction format. 0 is legacy, 1 is access list (EIP-2930),
2 is dynamic fee (EIP-1559), 3 is blob (EIP-4844) and 4 is
set code (EIP-7702).
{% enddocs %}

{% docs transaction_type_name %}
Human-readable name of the Ethereum transaction type.
{% enddocs %}

{% docs receipt_status %}
Outcome of the transaction. 1 means it succeeded and 0 means it failed.
{% enddocs %}

{% docs is_successful %}
True when the transaction succeeded (receipt_status = 1). Failed
transactions still pay their execution fee.
{% enddocs %}

{% docs is_block_matched %}
True when the transaction found its block in stg_ethereum__blocks.
{% enddocs %}

<!-- ===================== Transaction payload ===================== -->

{% docs transaction_nonce %}
Sender account nonce supplied with the transaction.
Used for transaction ordering and replay protection.
Not necessarily an exact count of transactions previously sent.
{% enddocs %}

{% docs input %}
Hexadecimal data supplied with the transaction. May contain
encoded function calls, arguments, contract creation code
or arbitrary data. Empty input (0x) does not independently
establish that a transaction is a simple ETH transfer.
{% enddocs %}

<!-- ===================== Transaction gas ===================== -->

{% docs transaction_gas_limit %}
Maximum amount of execution gas authorized by the sender.
{% enddocs %}

{% docs receipt_gas_used %}
Gas the transaction actually used. The sender pays for this
amount, not for the full gas_limit.
{% enddocs %}

{% docs receipt_cumulative_gas_used %}
Total gas used in the block up to and including this transaction.
For the last transaction in a block, it equals the block's gas_used.
{% enddocs %}

{% docs gas_price_wei %}
Price per unit of gas in wei, as reported by the node. For legacy
transactions, this is the price the sender set and paid. Use
effective_gas_price_wei for fee calculations.
{% enddocs %}

{% docs gas_price_gwei %}
gas_price_wei converted to gwei and cast to number(38, 9), which
loses no precision. For reading only; use the wei column for
calculations.
{% enddocs %}

{% docs effective_gas_price_wei %}
Price per unit of gas the sender actually paid, in wei. It equals
the block's base fee plus the priority fee (tip). Use this column
for all fee calculations.
{% enddocs %}

{% docs effective_gas_price_gwei %}
effective_gas_price_wei converted to gwei and cast to number(38, 9).
For reading only; use the wei column for calculations.
{% enddocs %}

{% docs max_fee_per_gas_wei %}
Highest total price per unit of gas the sender would pay, in wei.
Set only on EIP-1559 style transactions (type 2 and later). Null
for legacy and access list transactions.
{% enddocs %}

{% docs max_fee_per_gas_gwei %}
max_fee_per_gas_wei converted to gwei and cast to number(38, 9).
For reading only; use the wei column for calculations.
{% enddocs %}

{% docs max_priority_fee_per_gas_wei %}
Highest tip per unit of gas the sender offered the block producer,
in wei. Set only on EIP-1559 style transactions (type 2 and later).
Null for legacy and access list transactions.
{% enddocs %}

{% docs max_priority_fee_per_gas_gwei %}
max_priority_fee_per_gas_wei converted to gwei and cast to
number(38, 9). For reading only; use the wei column for calculations.
{% enddocs %}

{% docs base_fee_per_gas_wei %}
Protocol base fee per unit of gas in wei, burned under EIP-1559.
Exact integer value from the raw base_fee_per_gas; use this column
for all fee arithmetic (e.g. burned fee = receipt_gas_used *
base_fee_per_gas_wei). Null for blocks before the London hard fork
(block 12,965,000).
{% enddocs %}

{% docs base_fee_per_gas_gwei %}
Base fee per unit of gas in gwei, for readability only. Derived as
base_fee_per_gas_wei * 1e-9 and cast to number(38, 9), which is
lossless. Do not sum or multiply this column; use
base_fee_per_gas_wei. Null before London (block 12,965,000).
{% enddocs %}

{% docs priority_fee_per_gas_wei %}
Effective gas price minus base fee, per gas unit, in wei.
{% enddocs %}

{% docs priority_fee_per_gas_gwei %}
Priority fee per gas unit, in gwei.
{% enddocs %}

<!-- ===================== Value and fees ===================== -->

{% docs transaction_value_wei_approx %}
ETH amount specified in the transaction, expressed in wei.
Does not establish that the value was successfully transferred
and does not capture internal ETH transfers. The source FLOAT
representation makes this unsuitable for exact accounting.
{% enddocs %}

{% docs transaction_value_eth_approx %}
Approximate ETH amount specified in the transaction.
Converted from transaction_value_wei_approx by multiplying
by 0.000000000000000001. Retains the precision limitations
of the original source FLOAT value.
{% enddocs %}

{% docs execution_fee_wei %}
Total fee the sender paid to run the transaction, in wei
(receipt_gas_used * effective_gas_price_wei). It includes the
burned base fee and the tip. It excludes blob fees on type 3
transactions.
{% enddocs %}

{% docs execution_fee_eth %}
execution_fee_wei converted to ETH and cast to number(38, 18).
Use this column to report fees in ETH.
{% enddocs %}

{% docs burned_fee_wei %}
Base fee burned by the transaction (receipt_gas_used × base fee), in wei.
{% enddocs %}

{% docs burned_fee_eth %}
Burned base fee, in ETH.
{% enddocs %}

{% docs priority_fee_wei %}
Tip paid to the fee recipient (receipt_gas_used × priority fee per gas), in wei.
{% enddocs %}

{% docs priority_fee_eth %}
Tip paid to the fee recipient, in ETH.
{% enddocs %}

<!-- ===================== Block attributes ===================== -->

{% docs block_size_bytes %}
Size of the block in bytes.
{% enddocs %}

{% docs difficulty %}
Proof-of-work difficulty target for the block. Always 0 for
blocks produced after the Merge (proof of stake).
{% enddocs %}

{% docs block_nonce %}
Proof-of-work nonce (hex string). Always zero for blocks
produced after the Merge.
{% enddocs %}

{% docs gas_used %}
Total gas consumed by all transactions in the block.
{% enddocs %}

{% docs block_gas_limit %}
Maximum gas allowed in the block, set by the block producer.
{% enddocs %}

{% docs gas_utilization_pct %}
Percentage of the block's gas limit consumed
(100 * gas_used / gas_limit). Null when gas_limit is 0.

Values above 50 indicate utilization above the
EIP-1559 target.

Derived in the blocks staging model and reused
by downstream models where appropriate.
{% enddocs %}

{% docs transaction_count %}
Number of transactions included in the block.
{% enddocs %}

{% docs parent_hash %}
Hash of the preceding block. Links each block to its parent.
{% enddocs %}

{% docs extra_data %}
Arbitrary hex data set by the block producer (often a client or builder tag).
{% enddocs %}

{% docs logs_bloom %}
Bloom filter over the logs emitted by the block's transactions.
{% enddocs %}

{% docs state_root %}
Root hash of the world state trie after the block is applied.
{% enddocs %}

{% docs receipts_root %}
Root hash of the transaction receipts trie for the block.
{% enddocs %}

{% docs transactions_root %}
Root hash of the transactions trie for the block.
{% enddocs %}

{% docs sha3_uncles %}
Hash of the block's uncle (ommer) list. Constant empty-list hash post-Merge.
{% enddocs %}

<!-- ===================== Aggregated network metrics ===================== -->

{% docs total_hours %}
Number of UTC hours in the day that had at least one block.
Normally 24; a lower number points to missing data.
{% enddocs %}

{% docs total_blocks %}
Number of blocks produced in the period.
{% enddocs %}

{% docs total_transactions %}
Number of transactions in the period's blocks. 0 when there are none.
{% enddocs %}

{% docs successful_transactions %}
Number of transactions in the period that succeeded.
{% enddocs %}

{% docs failed_transactions %}
Number of transactions in the period that failed.
Failed transactions still pay fees.
{% enddocs %}

{% docs transaction_failure_rate_pct %}
Share of transactions that failed, as a percentage
(100 * failed_transactions / total_transactions).
Null when there are no transactions.
{% enddocs %}

{% docs total_gas_utilization_pct %}
Share of available gas that was used, as a percentage
(100 * total_gas_used / total_gas_limit). Worked out from the
totals, not by averaging per-block values. Null when
total_gas_limit is 0.
{% enddocs %}

{% docs avg_execution_fee_eth %}
Average fee paid per transaction, in ETH
(total_execution_fee_eth / total_transactions).
Null when there are no transactions.
{% enddocs %}

<!-- ===================== Ingestion metadata ===================== -->

{% docs last_modified %}
Modification timestamp supplied by the upstream
AWS public blockchain dataset. Its precise modification
semantics remain unverified.
{% enddocs %}

{% docs _source_file %}
Path of the staged file the row was loaded from.
{% enddocs %}

{% docs _file_last_modified %}
Last-modified time of the staged source file.
{% enddocs %}

{% docs _loaded_at %}
Timestamp at which Snowflake started scanning
the source file during ingestion.

Used for source freshness monitoring and data lineage.
{% enddocs %}
