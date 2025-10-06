-- peo_garnishment_task.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with dim_peo_contracts as (
    select *
    from {{ ref('dim_peo_contracts') }}
),

dim_contracts as (
    select *
    from {{ ref('dim_contracts') }}
),

fact_peo_garnishments as (
    select *
    from {{ ref('fact_peo_garnishments') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['fg.peo_garnishment_id', 'fg.peo_contract_id']) }} as peo_garnishment_task_id,
        fg.peo_contract_id,
        fg.organization_id,
        dc.client_legal_entity_id,
        fg.peo_garnishment_id,

        -- Strings
        pc.contract_oid as deel_contract_oid,
        pc.status as admin_contract_status,
        dc.company_name,
        fg.name,
        fg.status,
        fg.reject_reason,

        -- Dates & Timestamps
        fg.created_at,
        fg.requested_at,
        fg.rejected_at

    from dim_peo_contracts as pc
        left join dim_contracts as dc
            on pc.contract_id = dc.contract_id
        left join fact_peo_garnishments as fg
            on pc.peo_contract_id = fg.peo_contract_id
    where
        fg.peo_contract_id is not null
    group by all
)

select *
from final
