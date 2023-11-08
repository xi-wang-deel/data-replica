-- stg_gainsight_deel__da_picklist.sql

{{
  config(
    materialized = 'view',
    schema = 'gainsight_deel',
    tags = ['gainsight']
  )
}}

with final as (
    select
        --IDs
        gsid as picklist_id,
        relationship_type_id,
        reporting_category_id,

        -- Strings
        sp_type as success_plan_type,
        lower(category) as category,
        name as picklist_name,
        cta_type,

        -- Booleans
        is_for_success_plan,
        is_active,
        is_open_status,

        --Timestamps
        _fivetran_synced

    from {{ source('gainsight_customer_success', 'da_picklist') }}
    where _fivetran_deleted = false
)

select *
from final
