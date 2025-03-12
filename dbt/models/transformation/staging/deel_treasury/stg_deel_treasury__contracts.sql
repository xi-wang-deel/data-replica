-- stg_deel_treasury__contracts

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as contract_id,
        client_id as client_profile_id,
        creator_id as creator_profile_id,
        contractor_id as contractor_profile_id,
        hris_profile_id,
        team_id,
        eor_team_id,
        template_id,
        job_title_id,
        seniority_id,
        oid as contract_oid,
        client_legal_entity_id,
        -- Strings
        name,
        state,
        job_title_name,
        contract_type,
        first_sign,
        status,
        currency,
        country,
        timezone,
        invited_client_email,
        note,
        who_reports,
        invited_contractor_email,
        description,
        special_clause,
        client_signature,
        pdf,
        attachment,
        -- Numerics
        termination_notice_days,
        withholding_tax_percentage,
        approves,
        -- Booleans
        may_have_equity,
        is_main_income,
        country_specific_check_items_done,
        -- Dates
        signed_completion_date,
        effective_date,
        -- Timestamps
        additional_information_reviewed_at,
        contractor_signature,
        to_timestamp_ntz(created_at) as created_at,
        to_timestamp_ntz(updated_at) as updated_at,
        deleted_at,
        _fivetran_synced,
        completed_at,
        client_signed_at,
        contractor_signed_at
    from {{ source('deel_public', 'contract') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
