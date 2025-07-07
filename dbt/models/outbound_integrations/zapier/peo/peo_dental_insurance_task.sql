-- peo_dental_insurance_task.sql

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

dim_peo_contracts as (
    select *
    from {{ ref('dim_peo_contracts') }}
),

dim_contracts as (
    select *
    from {{ ref('dim_contracts') }}
),

peo_organization_applications as (
    select *
    from {{ ref('peo_organization_applications') }}
),

final as (
    select
        -- IDs
        {{
            dbt_utils.generate_surrogate_key([
                'poa.organization_id',
                'dc.client_legal_entity_id',
                'poa.legal_entity_public_id',
                'pc.peo_contract_id',
                'dc.contract_id'
            ])
        }} as peo_dental_insurance_task_id,
        poa.organization_id,
        dc.client_legal_entity_id,
        pc.peo_contract_id,
        dc.contract_id,

        -- Strings
        do.name as company_name,
        poa.legal_entity_public_id,
        do.peo_hrx_manager_email,
        do.poc_email,
        do.poc_first_name,
        do.poc_last_name,

        -- Booleans
        poa.is_medical_dental_vision_enabled,
        poa.is_compensation_insurance_enabled,

        -- Dates & Timestamps
        pc.peo_start_date,
        do.first_order_form_start_date

    from dim_peo_contracts as pc
        left join dim_organization as do
            on pc.organization_id = do.organization_id
        left join dim_contracts as dc
            on pc.contract_id = dc.contract_id
        left join peo_organization_applications as poa
            on pc.organization_id = poa.organization_id

    group by all
)

select *
from final
