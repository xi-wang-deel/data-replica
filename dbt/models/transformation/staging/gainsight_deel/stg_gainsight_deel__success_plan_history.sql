-- stg_gainsight_deel__success_plan_history.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    on_schema_change='append_new_columns',
    schema = 'gainsight_deel',
    tags = ['bi_daily'],
    full_refresh = false
  )
}}

/*
 * This table is for building a daily perspective into Gainsight success plan data over time.
 * We append each day so that we can track things like status changes on a success plan.
 */

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['gsid', 'current_date()']) }} as unique_key,
        current_date() as partition_date,
        *
    from {{ ref('base_gainsight_deel__success_plan') }}
    where _fivetran_deleted = false
/*
  * We utilize the base model as a source for the Gainsight success plans to ensure deletions are properly
  * captured in the history model.
  * Since the Fivetran connector for Gainsight doesn’t capture deletions, we’ve worked with Gainsight to access
  * a specific API for this data. This allows us to remove deleted records from our pipeline before staging
  * in the gainsight_deel base directory.
  */
)

select
    final.* exclude (monday_item_id_gc),
    try_to_number(final.monday_item_id_gc) as monday_item_id_gc
from final
{% if is_incremental() %}
    where partition_date > (select max(partition_date) from {{ this }}) -- add this condition to avoid duplicates on consecutive runs for the daily DAG
{% endif %}
