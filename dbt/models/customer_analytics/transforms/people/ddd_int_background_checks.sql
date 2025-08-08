-- ddd_int_background_checks.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with background_check_base as (
    select
        bc.public_id as background_check_id,
        bc.contract_oid,
        bc.check_individual_item_id,
        bc.status,
        bc.updated_at,
        bc.created_at,
        bci.name as name
    from {{ ref('stg_deel_verifications__background_checks') }} as bc
        inner join {{ ref('stg_deel_verifications__background_check_individual_items') }} as bci
            on bc.check_individual_item_id = bci.check_individual_item_id
    where
        bc.provider = 'CERTN'
        and bc.contract_oid is not null
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['bgc.background_check_id']) }} as unique_key,
        bgc.contract_oid,
        bgc.check_individual_item_id,
        bgc.name,
        bgc.status,
        bgc.updated_at,
        case
            when bgc.status in ('IN_PROGRESS') then 'PENDING'
            when bgc.status in ('CANCELLED') then 'CANCELED'
            when bgc.status in ('COMPLETE') then 'COMPLETED'
            when bgc.status in (
                'REQUESTED',
                'WAITING_CONTRACTOR_SIGNATURE',
                'DRAFT',
                'READY_TO_BE_REQUESTED'
            ) then 'REQUESTED'
            else bgc.status::text
        end as background_check_status
    from background_check_base as bgc
)

select *
from final
