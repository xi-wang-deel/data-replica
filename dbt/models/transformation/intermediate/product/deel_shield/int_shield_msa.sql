{{
  config(
    materialized = 'table',
    unique_key = 'msa_contract_id',
    schema = 'deel_shield',
    tags = ['hourly']
  )
}}

with shield_sows as (
    select *
    from {{ ref('stg_deel_shield__shield_sow') }}
),

shield_msa_data as (
    select *
    from {{ ref('stg_deel_shield__shield_msa_data') }}
),

contracts as (
    select *
    from {{ ref('stg_public__contract') }}
),

final as (
    select
        -- IDs
        smd.msa_contract_id,
        sw.shield_sow_id,
        smd.msa_data_id,
        sw.document_file_id,
        sw.remove_user_id,
        sw.shield_msa_datum_id,



        -- Strings
        sw.platform_fee_type,
        sw.delete_reason,
        sw.deposit_fee_type,
        smd.renewal_term,
        smd.interest_rate_calculation_type,
        smd.initial_term,

        -- Numerics
        smd.interest_rate,
        sw.consulting_fee,
        sw.deposit_fee,
        sw.platform_fee,
        sw.additional_fee,
        sw.setup_fee,
        sw.minimum_deposit_fee,
        sw.minimum_platform_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        smd.next_renewal_at,
        sw.sow_created_at,
        sw.sow_effective_date,
        sw.deleted_at

        -- Semi-structured data

    from
        shield_sow as sw
        left join shield_msa_data as smd
            on sw.shield_msa_datum_id = smd.msa_data_id
        left join contracts as c
            on c.contract_id = smd.msa_contract_id
)

select *
from final