-- ddd_int_shield_msas.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'int_ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with shield_contracts as (
    select
        contract_id,
        shield_agreement_datum_id
    from {{ ref('stg_deel_public_stream__shieldagreementdatumcontractconnections') }}
),

shield_agreements as (
    select
        shield_agreement_id,
        msa_contract_id,
        client_legal_entity_id
    from {{ ref('stg_deel_public_stream__shieldagreementdata') }}
),

final as (
    select
        shdc.contract_id as worker_contract_id,
        shda.msa_contract_id as shield_msa_contract_id,
        shda.client_legal_entity_id as shield_client_legal_entity_id
    from shield_contracts as shdc
        left join shield_agreements as shda
            on shdc.shield_agreement_datum_id = shda.shield_agreement_id
)

select *
from final
