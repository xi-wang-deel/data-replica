-- int_shield_msa

{{
  config(
    materialized = 'table',
    unique_key = 'contract_id',
    schema = 'deel_shield',
    tags = ['hourly']
  )
}}

with shield_sows as (
    select *
    from {{ ref('stg_deel_public__shield_sow') }}
),

shield_msa_data as (
    select *
    from {{ ref('stg_deel_public__shield_msa_data') }}
),

contracts as (
    select *
    from {{ ref('stg_deel_public__contract') }}
),

teams as (
    select *
    from {{ ref('stg_deel_public__teams') }}
),

final as (
    select
        -- IDs
        smd.contract_id,
        sw.shield_sow_id,
        smd.shield_msa_datum_id,
        sw.document_file_id,
        sw.remover_user_id,
        c.client_legal_entity_id,
        c.team_id,
        t.organization_id,
        t.owner_id,

        -- Strings
        sw.platform_fee_type,
        sw.deleted_reason,
        sw.deposit_fee_type,
        smd.renewal_term,
        smd.interest_rate_calculation_type,
        smd.initial_term,
        c.admin_dash_link,
        c.contract_oid,
        c.name,
        c.state,
        c.description,
        c.special_clause,
        c.attachment,

        -- Numerics
        smd.interest_rate,
        sw.consulting_fee,
        sw.deposit_fee,
        sw.platform_fee,
        sw.additional_fee,
        sw.setup_fee,

        -- Booleans

        -- Dates

        -- Timestamps
        smd.next_renewal_at,
        sw.sow_created_at,
        sw.sow_effective_at,
        c.completed_at,
        c.completion_date,
        c.client_signed_at,
        c.effective_date,
        c.status,
        c.created_at

        -- Semi-structured data

    from
        shield_sows as sw
        left join shield_msa_data as smd
            on sw.shield_msa_datum_id = smd.shield_msa_datum_id
        left join contracts as c
            on smd.contract_id = c.contract_id
        left join teams as t
            on c.team_id = t.team_id
)

select *
from final
qualify row_number() over (partition by contract_id order by sow_created_at desc) = 1
