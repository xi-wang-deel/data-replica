-- int_account_product_signals

{{ config(
   materialized = 'incremental',
   unique_key = 'unique_key',
   transient = false,
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

-- Import user/event data
with accounts_daily as (
    select *
    from {{ ref('int_salesforce_accounts_daily') }}
),

-- For the purpose of product signals, we can just assign to any account user under the correct profile; we will push to its
-- Contact rather than Lead anyway
account_users as (
    select
        contact_id,
        deel_client_profile_id,
        account_id,
        max_by(account_user_id, account_user_created_at) as account_user_id
    from {{ ref('int_account_users') }}
    where has_excluded_email_domain = false -- only include users with accepted email domains
    group by 1, 2, 3
),

accounts as (
    select * from {{ ref('stg_deel_public__salesforce_accounts') }}
),

amplitude_events as (
    select *
    from {{ ref('int_amplitude_events') }}
    {% if is_incremental() %}  --noqa
    where event_at >= (select max(event_at)::date from {{ this }}) - interval '7 days' --noqa
    {% endif %}  --noqa
),

misclassification_assessments as (
    select *
    from {{ ref('stg_deel_public__worker_misclassification_assessments') }}
    where
        is_ai_answered = false
        and misclassification_assessment_result = 'Employee'
        and assessment_status = 'COMPLETED'
    {% if is_incremental() %}  --noqa
        and created_at >= (select max(event_at)::date from {{ this }}) - interval '3 days' --noqa
    {% endif %}  --noqa
),

eor_contracts as (
    select *
    from {{ ref('int_eor_contracts') }}
    {% if is_incremental() %}  --noqa
    where quote_requested_at >= (select max(event_at)::date from {{ this }}) - interval '3 days' --noqa
    {% endif %}  --noqa
),

profiles as (
    select * from {{ ref('int_profile') }}
),

eor_sow as (
    select * from {{ ref('int_eor_sow') }}
),

amplitude_events_enriched as (
    select
        ae.*,
        cp.profile_id as client_profile_id,
        hp.profile_id as hris_profile_id
    from
        amplitude_events as ae
        left join profiles as cp
            on ae.client_profile_uuid = cp.profile_uuid
        left join profiles as hp
            on ae.hris_employee_profile_uuid = hp.profile_uuid
),

ic_contracts as (
    select *
    from {{ ref('int_contracts') }}
    where
        contract_type_main = 'ic'
        and contract_type_group in ('fixed', 'payg')
),

-- Signals
misclassification_assessment_submitted as (
    select
        ma.organization_id,
        null as client_profile_id,
        'misclassification_assessment' as event_category,
        listagg(ma.hris_profile_id::varchar, ', ') as event_label,
        'eor' as primary_product_code,
        ma.created_at + interval '3 days' as event_at
    from
        misclassification_assessments as ma
        left join eor_contracts as ec
            on
                ma.organization_id = ec.organization_id
                and ma.hris_profile_id = ec.hris_profile_id
                and datediff('day', ma.created_at, ec.quote_requested_at) <= 3
    where
        ec.organization_id is null
        and ma.created_at + interval '3 days' <= current_date
    group by all
),

temp_eor_quote_requested as (
    select
        organization_id,
        null as client_profile_id,
        'temp_eor_quote_opening_entity' as event_category,
        listagg(hris_profile_id::varchar, ', ') as event_label,
        'eor' as primary_product_code,
        quote_requested_at as event_at
    from eor_contracts
    where hiring_objective = 'TEMP_EOR_OPENING_ENTITY'
    group by all
),

eor_quote_requested as (
    select
        ec.organization_id,
        null as client_profile_id,
        'eor_quote_not_accepted_5_days' as event_category,
        listagg(ec.hris_profile_id::varchar, ', ') as event_label,
        'eor' as primary_product_code,
        ec.quote_requested_at + interval '5 days' as event_at
    from
        eor_contracts as ec
        left join eor_sow as es
            on
                ec.active_eor_sow_id = es.eor_sow_id
                and datediff('day', ec.quote_requested_at, es.client_signed_at) <= 5
    where
        es.eor_sow_id is null
        and ec.quote_requested_at + interval '5 days' <= current_date
    group by all
),

active_ic_contract_created_18m as (
    select
        organization_id,
        null as client_profile_id,
        'ic_contract_18m' as event_category,
        null as event_label,
        'eor' as primary_product_code,
        created_at::date + interval '18 months' as event_at
    from ic_contracts
    where
        actual_end_date is null
        and created_at::date + interval '18 months' <= current_date
    group by all
),

active_ic_contract_created_24m as (
    select
        organization_id,
        null as client_profile_id,
        'ic_contract_24m' as event_category,
        null as event_label,
        'eor' as primary_product_code,
        -- +1 hour as tie breaker for events coincide with ic_contract_18m event
        (created_at::date + interval '24 months') + interval '1 hour'  as event_at
    from ic_contracts
    where
        actual_end_date is null
        and created_at + interval '24 months' <= current_date
    group by all
),

employee_cost_calculator as (
    select
        aee.organization_id,
        aee.client_profile_id,
        'employee_cost_calculator' as event_category,
        listagg(aee.hris_profile_id, ', ') as event_label,
        'eor' as primary_product_code,
        aee.event_at + interval '2 days' as event_at
    from amplitude_events_enriched as aee
        left join ic_contracts as cc
            on
                aee.organization_id = cc.organization_id
                and aee.hris_profile_id = cc.hris_profile_id
                and aee.event_action = 'contract_created'
                and datediff('day', aee.event_at, cc.created_at) <= 2
    where
        aee.event_type in ('EOR Cost Calculator - Calculate costs', 'EOR Cost Calculator - Employee Cost Calculated')
        and cc.hris_profile_id is null
        and aee.event_at + interval '2 days' <= current_date
    group by all
),

unioned as (
    select * from misclassification_assessment_submitted
    union distinct
    select * from temp_eor_quote_requested
    union distinct
    select * from eor_quote_requested
    union distinct
    select * from employee_cost_calculator
    union distinct
    select * from active_ic_contract_created_18m
    union distinct
    select * from active_ic_contract_created_24m
),

-- Assign a contact to MQL. If one of the events has client profile information, qualify that/those contact(s). If not,
-- qualify the main POC for the account
account_product_signal_contact as (
    select
        coalesce(aue.account_user_id, aua.account_user_id) as account_user_id,
        a.sf_account_id as account_id,
        u.event_category,
        'product_lead_qualified' as event_action,
        u.event_label,
        null as event_engagement_level,
        u.primary_product_code as event_products_of_interest,
        u.event_at::timestamp_tz as event_at
    from
        unioned as u
        left join accounts as a
            on u.organization_id = a.organization_id
        left join account_users as aue
            on
                u.client_profile_id = aue.deel_client_profile_id
                and a.sf_account_id = aue.account_id
        left join accounts_daily as ad
            on
                a.sf_account_id = ad.account_id
                and u.event_at::date - interval '1 day' = ad.partition_date
        left join account_users as aua
            on
                ad.account_main_poc_contact_id = aua.contact_id
                and a.sf_account_id = aua.account_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['account_user_id', 'event_action', 'event_category', 'event_engagement_level', 'event_label', 'event_at']
        ) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(
            ['event_action', 'event_category', 'event_engagement_level']
        ) }} as event_unique_key,
        *
    from account_product_signal_contact
    where account_user_id is not null and event_at::date <= current_date
)

select * from final
