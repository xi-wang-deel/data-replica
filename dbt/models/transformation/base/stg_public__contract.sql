-- stg_public__contract.sql

{{
  config(
    materialized = 'view',
    schema = 'dbt_base',
    tags = ['hourly']
  )
}}


select
    contract_id,
    client_profile_id,
    contractor_profile_id,
    hris_profile_id,
    client_legal_entity_id,
    creator_profile_id,
    team_id,
    eor_team_id,
    template_id,
    job_title_id,
    seniority_id,
    contract_oid,
    'https://admin.deel.network/contracts/' || contract_oid as admin_dash_link,
    name,
    state,
    job_title_name,
    contract_type,
    case
        when contract_type in ('payg_milestones') then 'milestone'
        when contract_type in ('ongoing_time_based') then 'fixed'
        when contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 'payg'
        when contract_type in ('eor', 'employee') then 'eor'
        else 'other'
    end as contract_type_group,
    completed_at,
    completion_date,
    effective_date,
    client_signed_at,
    contractor_signed_at,
    first_sign,
    status,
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
        else timezone
    end as timezone,
    termination_notice_days,
    withholding_tax_percentage,
    invited_client_email,
    note,
    who_reports,
    approves,
    invited_contractor_email,
    invited_contractor_email is not null as is_contractor_invited,
    may_have_equity,
    description,
    special_clause,
    client_signature,
    pdf,
    attachment,
    additional_information_reviewed_at,
    signed_completion_date,
    contractor_signature,
    is_main_income,
    country_specific_check_items_done,
    case
        when contract_type in ('global_payroll', 'shield_msa') then
            iff(status in ('in_progress', 'processing_payment', 'waiting_for_client_payment'), true, false)
        else
            iff(status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')
            and completed_at is null
            and client_signed_at is not null
            and contractor_signed_at is not null, true, false)
    end as is_active_now,
    ifnull(data['docsAreMandatory']::string, 'true') as has_required_docs,
    data,
    created_at,
    updated_at,
    case
        when termination_notice_days = 0 then '1. 0'
        when termination_notice_days <= 9 then '2. 1-9'
        when termination_notice_days >= 10 then '3. 10+'
    end as termination_notice_days_group,
    iff(client_signed_at is not null and contractor_signed_at is not null, datediff('day', created_at, greatest(client_signed_at, contractor_signed_at)), null) as time_to_countersign,
    iff(datediff('day', current_timestamp(), effective_date) >= 0, datediff('day', current_timestamp(), effective_date), null) as days_to_start,
    case
        when datediff('day', current_timestamp(), effective_date) between 0 and 1 then 'a) Starting in 1 day'
        when datediff('day', current_timestamp(), effective_date) between 2 and 3 then 'b) Starting in 3 days'
        when datediff('day', current_timestamp(), effective_date) between 4 and 5 then 'c) Starting in 5 days'
        when datediff('day', current_timestamp(), effective_date) between 6 and 10 then 'd) Starting in 10 days'
        when datediff('day', current_timestamp(), effective_date) > 10 then 'e) Starting after 10 days'
    end as days_to_start_bucket

from {{ active_snapshot('contract_snapshot') }}
