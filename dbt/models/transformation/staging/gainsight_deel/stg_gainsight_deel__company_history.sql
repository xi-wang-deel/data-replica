-- stg_gainsight_deel__company_history.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    on_schema_change='append_new_columns',
    schema = 'gainsight_deel',
    tags = ['daily'],
    full_refresh = false
  )
}}

-- This table is for building a daily perspective into Gainsight Company API data over time
-- We append each day so that we can track things like churn reasons historically

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id_2_gc', 'current_date()']) }} as unique_key,
        current_date() as partition_date,
        *
    from {{ source('gainsight_customer_success', 'company') }}
    where
        organization_id_2_gc != '46043'
        and _fivetran_deleted = false
        and try_to_numeric(organization_id_2_gc) is not null -- remove salesforce accounts that are filtered from gainsight
    qualify row_number() over (partition by organization_id_2_gc order by created_date desc) = 1
)

select *
from final
{% if is_incremental() %}
    where partition_date > (select max(partition_date) from {{ this }}) -- add this condition to avoid duplicates on consecutive runs for the daily DAG
{% endif %}
