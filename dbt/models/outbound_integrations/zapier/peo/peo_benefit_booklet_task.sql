-- peo_benefit_booklet_task.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'zapier',
    tags = ['daily']
) }}

with dim_organization as (

    select *
    from {{ ref('dim_organization') }}
    where
        total_contracts_ever > 0
        or account_id is not null
        or is_deel_it_enabled

),

dim_contracts as (

    select *
    from {{ ref('dim_contracts') }}

),

dim_peo_contracts as (

    select *
    from {{ ref('dim_peo_contracts') }}

),

peo_organization_applications as (

    select *
    from {{ ref('peo_organization_applications') }}

),

final as (

    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['do.organization_uuid', 'dc.client_legal_entity_id', 'poa.legal_entity_public_id', 'dpc.contract_id']) }}
            as peo_benefit_booklet_task_id,
        do.organization_uuid,
        poa.organization_id,
        dc.client_legal_entity_id,

        -- Strings
        do.name as company_name,
        poa.legal_entity_public_id,
        do.peo_hrx_manager_email,

        -- Booleans
        poa.is_medical_dental_vision_enabled,
        poa.is_compensation_insurance_enabled,

        -- Dates & Timestamps
        dpc.peo_start_date

    from dim_peo_contracts as dpc
        left join dim_organization as do
            on dpc.organization_id = do.organization_id
        left join dim_contracts as dc
            on dpc.contract_id = dc.contract_id
        left join peo_organization_applications as poa
            on dpc.organization_id = poa.organization_id

    group by all

)

select *
from final
