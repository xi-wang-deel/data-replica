-- fact_contracts

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['hourly', 'postgres_rds_dimensions', 'transform']
) }}

with contracts_with_last_info as (
    select
        *,
        iff(row_number() over (partition by contractor_profile_id order by created_at desc) = 1, true, false) as is_latest_contract_for_contractor
    from {{ ref('stg_deel_public__contract') }}
    where
        {{ filter_out_test_profile_id('contractor_profile_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_profile_id('client_profile_id') }} -- TODO: this should be only in one place before/after snapshot
        and {{ filter_out_test_contract_id('contract_id') }} -- TODO: this should be only in one place before/after snapshot
),

update_of_contractor_signed_date as (
    select
        contract_id,
        min(updated_at) as contractor_signed_at_updated_date
    from {{ ref('contract_snapshot') }}
    where contractor_signed_at is not null
    group by 1
),

salary_missing_country as (
    select distinct
        job_title,
        seniority_level
    from {{ ref('fact_salary_insights') }}
),

salary_missing_seniority as (
    select distinct
        job_title,
        country
    from {{ ref('fact_salary_insights') }}
),

salary_missing_jobtitle as (
    select distinct
        seniority_level,
        country
    from {{ ref('fact_salary_insights') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

inv_first_last as (
    select
        contract_id,
        min(paid_at) as first_payment_at,
        max(paid_at) as last_payment_at
    from {{ ref('base_invoices') }}
    where
        is_paid = true
    group by 1
),

payment_cycle_status as (
    select
        contract_id,
        due_at as next_payment_due_at,
        status as payment_cycle_status
    from {{ ref('stg_deel_public__payment_cycle') }}
    qualify row_number() over (partition by contract_id order by created_at desc, start_at desc) = 1
),

last_status_change as (
    select
        s.contract_id,
        max(status_updated_at) as last_status_updated_at
    from {{ ref('fact_contract_statuses_history') }} s
    group by 1
),

-- Note: There is no need to have an aditional CTE if there are no aggregations
start_date_buffer as (
    select
        country_code,
        start_date_buffer
    from {{ ref('dim_eor_country_data') }}
    where start_date_buffer is not null
    qualify row_number() over (partition by country_code order by start_date_buffer desc) = 1
),

tags as (
    select
        et.contract_id,
        array_agg(t.name) as current_tags
    from {{ ref('stg_deel_public__entity_tags') }} et
    left join {{ ref('stg_deel_public__tags') }} t on et.tag_id = t.id
    where et.contract_id is not null
    group by 1
),

contract_first_version as (
    select
        contract_id,
        effective_date as start_date_on_creation,
        completion_date as end_date_on_creation
    from {{ ref('contract_snapshot') }}
    qualify row_number() over (partition by contract_id order by dbt_valid_from asc) = 1
),

payg_work_submitted as (
    select distinct contract_id
    from
        {{ ref('fact_hourly_report') }}
    where
        date_trunc(month, reported_at) >= date_trunc(month, current_date)
        and status not in ('new', 'not_payable', 'declined')
        and type not in ('deduction', 'time_off')
),

-- this is the timestamp of the last invitation sent by the creator of the contract (i.e. client or contractor) to the other signing party (i.e. client or contractor)
invitation_sent_at as (
    select
        contract_id,

        -- taking the last invitation in case of multiple invitations sent
        max(case
                when invited_contractor_email is not null
                then created_at
            end) as contractor_invited_at,
        max(case
                when invited_client_email is not null
                then created_at
            end) as client_invited_at

    from {{ ref('int_contract_action_events') }}

    -- INVITE_CONTRACT can refer both to the invitation sent to the contractor or the invitation sent to the client
    where event_action = 'INVITE_CONTRACTOR'
    group by 1
),

premium_contracts as (
    -- removing duplicates (there should not be any with the below filters in place, but adding anyway to ensure the DAG will not fail (fact_contracts has a test on unique contract_id))
    select distinct contract_id

    -- taking from Guarantees rather than guarantees_snapshot rather than deel_premium because otherwise it creates a circular logic and it does not compile
    from {{ ref('stg_deel_public__guarantees') }}

    -- filters indicating Premium contracts
    where eligible = 'TRUE' and assessment = 'APPROVED' and plan is not null
),

ic_paid_work_last_complete_month as (
    select
        h.contract_id,
        sum(h.total_usd) as ic_paid_work_last_complete_month

    from {{ ref('fact_hourly_report') }} as h
        left join contracts_with_last_info as c
            on h.contract_id = c.contract_id

    where 1 = 1
    -- filtering for IC contracts only
    and c.contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks', 'payg_milestones')
    -- filtering for work submissions for fixed, payg fixed, payg task and milestone contracts
    and h.type in ('work', 'task', 'milestone')
    -- filtering for work submitted in the last completed month
    and h.created_at between add_months(date_trunc('month', current_date()), -1) and date_trunc('month', current_date())
    -- that has been paid
    and h.status = 'paid'
    group by
        1
),

w9_required_contracts as (
    select
        contract_id,
        true as is_w9_tax_form_required,
        has_w9_tax_form_uploaded
    from {{ ref('int_w9_required_profiles') }}
),

has_benefit_flag as (
    select distinct
        c.contract_id,
        coalesce(b.contract_id is not null, false) as has_benefits
    from
        {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('base_eor_healthcare_events') }} as b
            on b.contract_id = c.contract_id
),

was_mass_upload_contract_flag as (
    select distinct
        c.contract_id,
        coalesce(mu.contract_id is not null, false) as was_in_mass_upload
    from
        {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__spreadsheet_import_jobs') }} as mu
            on mu.contract_id = c.contract_id
),

has_background_check as (
    select distinct
        c.contract_oid,
        coalesce(bc.contract_oid is not null, false) as has_background_check
    from
        {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__background_checks') }} as bc
            on bc.contract_oid = c.contract_oid
),

gp_contract_start_date as (
    select
        de.contract_oid,
        et.start_date as gp_start_date,
        et.rate
    from
        {{ ref('stg_deel_employment__employments') }} as de
        left join {{ ref('stg_deel_employment__employment_terms') }} as et
            on et.employment_id = de.employment_id
    where
        de.gp_contract_id is not null
        and et.status = 'ACTIVE'
    qualify row_number() over (partition by de.contract_oid order by et.created_at desc) = 1
),

eligible_for_advance as (
    select distinct
        ei.contractor_id,
        ei.validity_start_at::date as validity_start_date,
        ei.validity_end_at::date as validity_end_date
    from {{ ref('fact_advance_eligibility_intervals') }} as ei
    where ei.validity_end_at is null
),

salesforce_owner as (
    select
        account_owner_id,
        try_to_numeric(organization_id) as organization_id
    from {{ ref('stg_salesforce_deel__accounts') }}
    qualify row_number() over (partition by try_to_numeric(organization_id) order by account_created_at desc) = 1
),

employee_organization as (
    select
        cs_employee.contract_id,
        bt.team_id,
        bt.organization_id
    from contracts_with_last_info cs_employee
    left join {{ ref('base_eor_contracts') }} bec
        on bec.employee_contract_id = cs_employee.contract_id
    left join contracts_with_last_info cs_eor
        on cs_eor.contract_id = bec.contract_id
    left join {{ ref('base_team') }} as bt
        on cs_eor.team_id = bt.team_id
    where cs_employee.contract_type = 'employee'
),

final as (
select
    cs.contract_id,
    cs.client_profile_id,
    cs.contractor_profile_id,
    cs.hris_profile_id,
    cs.client_legal_entity_id,
    cs.creator_profile_id,
    coalesce(cs.team_id, eo.team_id) as team_id,
    cs.eor_team_id,
    coalesce(bt.organization_id, eo.organization_id) as organization_id,
    saoh.account_owner_id as owner_id,

    cs.template_id,
    cs.job_title_id,
    cs.seniority_id,

    cs.contract_oid,
    'https://admin.deel.network/contracts/' || cs.contract_oid as admin_dash_link,
    cs.name,
    cs.state,
    cs.job_title_name,
    ss.seniority_level as seniority_level,
    ss.seniority_name as seniority_name,
    cs.contract_type,
    cs.contract_type_group,
    cs.contract_type_main,

    cs.is_latest_contract_for_contractor,
    cs.completed_at,
    cs.completion_date,

    bec.eor_expected_pay_date,
    cs.effective_date,
    cs.initial_effective_date,
    cs.client_signed_at,
    cs.contractor_signed_at,
    cs.first_sign,
    gp.gp_start_date,
    cs.status,
    scs.contract_id is not null as is_shielded,
    sas.msa_contract_id as shield_msa_contract_id,
    p.contract_id is not null as is_premium,

    cs.currency,
    cs.country,
    cs.timezone,

    cs.termination_notice_days,

    cs.withholding_tax_percentage,
    cs.invited_client_email,
    isa.client_invited_at,
    cs.note,
    cs.who_reports,
    cs.approves,

    cs.invited_contractor_email,
    isa.contractor_invited_at,
    coalesce(cs_employee.invited_contractor_email, cs.invited_contractor_email) as invited_employee_or_contractor_email, -- For EOR type take this info from employee contract
    coalesce(cs_employee.name, cs.name) as employee_or_contractor_name, -- For EOR type take this info from employee contract
    case
        when cs.invited_contractor_email is not null then 1
        else 0
    end as is_contractor_invited,
    cs.may_have_equity,
    cs.description,
    cs.special_clause,
    cs.client_signature,
    cs.pdf,
    cs.attachment,
    cs.additional_information_reviewed_at,
    cs.signed_completion_date,
    cs.contractor_signature,
    cs.is_main_income,
    cs.country_specific_check_items_done,
    cs.is_active_now, -- !!! outdated, should no longer be used, is_contract_currently_active_now contains the updated activity logic
    bec.has_work_visa,
    bec.has_mobility_management_fee_subscription,
    cs.national_register_number,
    cs.created_at,
    cs.updated_at,
    i.first_payment_at,
    i.last_payment_at,
    case
        when i.contract_id is null then 'no_payment'
        when date_trunc('month', i.first_payment_at) = date_trunc('month', current_date) then 'new'
        else 'renewal'
    end as new_or_renewal_payment,
    cs.termination_notice_days_group,
    cs.time_to_countersign,
    cs.days_to_start,
    cs.days_to_start_bucket,
    pc.next_payment_due_at,
    pc.payment_cycle_status,
    case
        when datediff('day',cs.created_at,current_date()) > 30 then ' 30 days +'
        else to_char(cs.created_at, 'yyyy-mm-dd')
    end as created_date_category,
    uocsd.contractor_signed_at_updated_date,

    -- Salary Insights
    case
        when date(cs.created_at) < '2021-11-29' then null  -- not in product before this date
        else iff(smn.job_title is not null, true, false)
    end as is_salary_insight_match,
    smn.confidence,
    iff(smc.job_title is not null, true, false) as is_only_missing_country,
    iff(sms.job_title is not null, true, false) as is_only_missing_seniority,
    iff(smj.seniority_level is not null, true, false) as is_only_missing_jobtitle,
    case
        when ws.scale = 'hourly' then 240
        when ws.scale = 'daily' then 30
        when ws.scale = 'weekly' then 4
        when ws.scale = 'biweekly' then 2
        when ws.scale = 'semimonthly' then 2
        when ws.scale = 'monthly' then 1
    end as month_scaling,
    ws.cycle_scale as payment_cycle_scale,
    case
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 < ((smn.d1 / fxsmn.fx_rate) / fxsmn.fx_rate) then 0
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d1 / fxsmn.fx_rate) + (((smn.d9 / fxsmn.fx_rate) - (smn.d1 / fxsmn.fx_rate)) / 10) then 1
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d1 / fxsmn.fx_rate) + (2 * ((smn.d9 / fxsmn.fx_rate) - (smn.d1 / fxsmn.fx_rate)) / 10) then 2
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d1 / fxsmn.fx_rate) + (4 * ((smn.d9 / fxsmn.fx_rate) - (smn.d1 / fxsmn.fx_rate)) / 10) then 4
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d1 / fxsmn.fx_rate) + (5 * ((smn.d9 / fxsmn.fx_rate) - (smn.d1 / fxsmn.fx_rate)) / 10) then 5
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d1 / fxsmn.fx_rate) + (6 * ((smn.d9 / fxsmn.fx_rate) - (smn.d1 / fxsmn.fx_rate)) / 10) then 6
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d1 / fxsmn.fx_rate) + (7 * ((smn.d9 / fxsmn.fx_rate) - (smn.d1 / fxsmn.fx_rate)) / 10) then 7
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d1 / fxsmn.fx_rate) + (8 * ((smn.d9 / fxsmn.fx_rate) - (smn.d1 / fxsmn.fx_rate)) / 10) then 8
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d1 / fxsmn.fx_rate) + (9 * ((smn.d9 / fxsmn.fx_rate) - (smn.d1 / fxsmn.fx_rate)) / 10) then 9
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 <= (smn.d9 / fxsmn.fx_rate) then 10
        when (ws.rate / fxcs.fx_rate) * month_scaling * 12 > (smn.d9 / fxsmn.fx_rate) then 11
    end as salary_histogram_bucket,
    gp.rate,
    -- Other Columns
    lsc.last_status_updated_at,
    sdb.start_date_buffer as eor_start_date_buffer,
    ws_pending.contract_id is not null as has_pending_ws,
    t.current_tags,
    iff(cfv.start_date_on_creation is not null, true, false) as has_start_date_on_creation,
    iff(cfv.end_date_on_creation is not null, true, false) as has_end_date_on_creation,
    iff(cs.contract_type_group in ('payg'), pmws.contract_id is not null, null) as has_work_submitted_payg,
    coalesce(ipw.ic_paid_work_last_complete_month, 0) as ic_paid_work_last_complete_month,
    coalesce(w9rc.is_w9_tax_form_required, false) as is_w9_tax_form_required,
    coalesce(w9rc.has_w9_tax_form_uploaded, false) as has_w9_tax_form_uploaded,
    coalesce(hbf.has_benefits, false) as has_benefits,
    coalesce(wmu.was_in_mass_upload, false) as was_in_mass_upload,
    coalesce(hbc.has_background_check, false) as has_background_check,
    case
        when cs.created_at < '2023-10-01'
            and orgl.legal_entity_country_code not in ('US', 'CA')
            and cs.contract_type not in ('eor', 'payg_milestones', 'milestones', 'ongoing_time_based', 'payg_tasks', 'pay_as_you_go_time_based', 'time_based')
            and cs.country not in {{ list_bgc_eligible_countries() }}
            then false
        else true
    end as is_background_check_eligible_at_creation,
    cs.custom_template_id,
    -- Activity info for contracts
    cad.activated_at,
    cad.deactivated_at,
    cad.is_active_now as is_contract_currently_active_now, -- this includes internal eors as well
    -- I9 statuses
    i9_sections_2.status as i9_sections_2_status,
    i9_sections_1.status as i9_sections_1_status,
    ea.contractor_id is not null as is_eligible_for_advance

from
    contracts_with_last_info as cs
    left join {{ ref('base_team') }} as bt
        on cs.team_id = bt.team_id
    left join {{ ref('base_eor_contracts') }} as bec
        on bec.contract_id = cs.contract_id
    left join contracts_with_last_info as cs_employee
        on bec.employee_contract_id = cs_employee.contract_id
    left join inv_first_last as i
        on cs.contract_id = i.contract_id
    left join payment_cycle_status as pc
        on cs.contract_id = pc.contract_id
    left join {{ ref('stg_deel_public__seniority') }} as ss
        on cs.seniority_id = ss.seniority_id
    left join update_of_contractor_signed_date uocsd
        on uocsd.contract_id = cs.contract_id
     left join employee_organization eo
        on eo.contract_id = cs.contract_id

    -- Salary insight joins
    left join {{ ref('fact_salary_insights') }} as smn
        on lower(smn.job_title) = lower(cs.job_title_name)
        and smn.seniority_level = iff(cs.seniority_id = 34, 2, cs.seniority_id)
        and smn.country = cs.country
        and date(cs.created_at) >= '2021-11-29'
        and smn.created_at <= cs.created_at
    -- coverage increases over time for salary insights but we take all-time for missing 1 field
    left join salary_missing_country smc
        on lower(smc.job_title) = lower(cs.job_title_name)
        and smc.seniority_level = cs.seniority_id
        and date(cs.created_at) >= '2021-11-29'
    left join salary_missing_seniority sms
        on lower(sms.job_title) = lower(cs.job_title_name)
        and sms.country = cs.country
        and date(cs.created_at) >= '2021-11-29'
    left join salary_missing_jobtitle smj
        on smj.seniority_level = cs.seniority_id
        and smj.country = cs.country
        and date(cs.created_at) >= '2021-11-29'
    left join {{ ref('stg_deel_public__work_statements') }} as ws
        on ws.contract_id = cs.contract_id
        and ws.status = 'active'
    left join conversion fxcs
        on fxcs.to_currency = cs.currency
        and fxcs.conversion_date = cs.created_at::date
    left join conversion fxsmn
        on fxsmn.to_currency = smn.currency
        and fxsmn.conversion_date = '2021-11-29'
    left join salesforce_owner as saoh
        on bt.organization_id = saoh.organization_id
    left join last_status_change lsc
        on lsc.contract_id = cs.contract_id
    left join {{ ref('stg_deel_public__shield_contracts') }} scs
        on scs.contract_id = cs.contract_id
    left join {{ ref('stg_deel_public__shield_agreements') }} sas
        on sas.shield_agreement_id = scs.shield_agreement_datum_id
    left join start_date_buffer sdb
        on sdb.country_code = cs.country
        and cs.contract_type in ('eor', 'employee')
    left join {{ ref('stg_deel_public__work_statements') }} as ws_pending
        on ws_pending.contract_id = cs.contract_id
        and ws_pending.status = 'pending'
        --and ws_pending.client_signature is null
    left join tags t
        on t.contract_id = cs.contract_id
    left join contract_first_version cfv
        on cs.contract_id = cfv.contract_id
    left join payg_work_submitted pmws
        on cs.contract_id = pmws.contract_id
    left join invitation_sent_at isa
        on cs.contract_id = isa.contract_id
    left join premium_contracts p
        on cs.contract_id = p.contract_id
    left join ic_paid_work_last_complete_month ipw
        on cs.contract_id = ipw.contract_id
    left join w9_required_contracts as w9rc
        on cs.contract_id = w9rc.contract_id
    left join has_benefit_flag as hbf
        on cs.contract_id = hbf.contract_id
    left join was_mass_upload_contract_flag as wmu
        on cs.contract_id = wmu.contract_id
    left join has_background_check as hbc
        on cs.contract_oid = hbc.contract_oid
    left join {{ ref('int_all_contracts_activation_dates') }} as cad
        on cs.contract_oid = cad.contract_oid
    left join {{ ref('i9_sections_2') }} as i9_sections_2
        on i9_sections_2.contract_id = cs.contract_id
    left join {{ ref('i9_sections_1') }} as i9_sections_1
        on i9_sections_1.contract_id = cs.contract_id
    left join gp_contract_start_date as gp
        on gp.contract_oid = cs.contract_oid
    left join eligible_for_advance as ea
        on cs.contractor_profile_id = ea.contractor_id
    left join {{ ref('base_organization') }} as orgl
        on coalesce(bt.organization_id, eo.organization_id) = orgl.organization_id
)

select *
from final
