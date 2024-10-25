-- stg_deel_public__contract.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as contract_id,
        oid as contract_oid,
        client_legal_entity_id,
        client_id as client_profile_id,
        contractor_id as contractor_profile_id,
        creator_id as creator_profile_id,
        eor_team_id,
        hris_profile_id,
        team_id,
        template_id,
        job_title_id,
        seniority_id,
        document_template_id as custom_template_id,

        -- Strings
        'https://admin.deel.network/contracts/' || contract_oid as admin_dash_link,
        status,
        name,
        state,
        job_title_name,
        contract_type,
        case
            when contract_type = 'payg_milestones' then 'milestone'
            when contract_type = 'ongoing_time_based' then 'fixed'
            when contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 'payg'
            when contract_type = 'eor' then 'eor'
            when contract_type = 'hris_direct_employee' then 'hris'
            when contract_type = 'contractor_outside_deel' then 'cmod'
            when contract_type = 'global_payroll' then 'gp'
            when contract_type = 'peo' then 'peo'
        end as contract_type_group,
        case
            when contract_type in ('pay_as_you_go_time_based', 'payg_tasks', 'ongoing_time_based', 'payg_milestones') then 'ic'
            when contract_type = 'eor' then 'eor'
            when contract_type = 'hris_direct_employee' then 'hris'
            when contract_type = 'contractor_outside_deel' then 'cmod'
            when contract_type = 'global_payroll' then 'gp'
            when contract_type = 'peo' then 'peo'
        end as contract_type_main,
        first_sign,
        currency,
        country,
        case timezone
            when 'Europe/Saratov' then 'Etc/GMT-4'
            when 'Africa/Casablanca' then 'Etc/GMT-1'
            when 'Europe/Saratov' then 'Etc/GMT-4'
            when 'Asia/Atyrau' then 'Etc/GMT-5'
            when 'Asia/Qostanay' then 'Etc/GMT-6'
            when 'Asia/Yangon' then 'Asia/Rangoon'
            when 'Asia/Famagusta' then 'Asia/Nicosia'
            when 'America/Nuuk' then 'America/Godthab'
            when 'America/Punta_Arenas' then 'America/Santiago'
            when 'London' then 'Europe/London'
            when 'New York' then 'America/New_York'
            else timezone
        end as timezone,
        invited_client_email,
        note,
        who_reports,
        invited_contractor_email,
        description,
        special_clause,
        client_signature,
        pdf,
        attachment,
        contractor_signature,
        lower(data['additionalInfo']['gender']::string) as gender,
        data['additionalInfo']['nrn']::string as national_register_number,
        case
            when termination_notice_days = 0 then '1. 0'
            when termination_notice_days <= 9 then '2. 1-9'
            when termination_notice_days >= 10 then '3. 10+'
        end as termination_notice_days_group,
        iff(datediff('day', current_timestamp(), effective_date) >= 0, datediff('day', current_timestamp(), effective_date), null) as days_to_start,

        -- Numbers
        termination_notice_days,
        withholding_tax_percentage,
        approves,
        iff(
            client_signed_at is not null and contractor_signed_at is not null,
            datediff('day', created_at, greatest(client_signed_at, contractor_signed_at)),
            null
        ) as time_to_countersign,
        case
            when datediff('day', current_timestamp(), effective_date) between 0 and 1 then 'a) Starting in 1 day'
            when datediff('day', current_timestamp(), effective_date) between 2 and 3 then 'b) Starting in 3 days'
            when datediff('day', current_timestamp(), effective_date) between 4 and 5 then 'c) Starting in 5 days'
            when datediff('day', current_timestamp(), effective_date) between 6 and 10 then 'd) Starting in 10 days'
            when datediff('day', current_timestamp(), effective_date) > 10 then 'e) Starting after 10 days'
        end as days_to_start_bucket,

        -- Booleans
        invited_contractor_email is not null as is_contractor_invited,
        may_have_equity,
        is_main_income,
        country_specific_check_items_done,
        coalesce(data['docsAreMandatory']::string, 'true') as has_required_docs,
        is_paid_outside_of_deel,

        -- Dates
        to_timestamp_ntz(case
            when status in ('in_progress', 'processing_payment', 'waiting_for_client_payment') then null
            else completed_at
        end) as completed_at,
        to_timestamp_ntz(completion_date) as completion_date,
        effective_date,
        initial_effective_date,
        signed_completion_date,

        -- Timestamps
        to_timestamp_ntz(client_signed_at) as client_signed_at,
        to_timestamp_ntz(contractor_signed_at) as contractor_signed_at,
        additional_information_reviewed_at,
        to_timestamp_ntz(activated_at) as activated_at,
        to_timestamp_ntz(deactivated_at) as deactivated_at,
        to_timestamp_ntz(created_at) as created_at,
        to_timestamp_ntz(updated_at) as updated_at,
        _fivetran_synced,
        -- Variant
        data

    from {{ source('deel_public', 'contract') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
        and {{ filter_out_test_profile_id('client_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_profile_id('creator_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_profile_id('contractor_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_contract_id('id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_team_id('team_id') }} -- TODO: this should be only in one place before/after snapshot
)

select *
from final
