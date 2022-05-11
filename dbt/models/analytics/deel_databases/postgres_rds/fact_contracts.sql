{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

with contracts_with_last_info as (
    select
        *,
        iff(row_number() over (partition by contractor_profile_id order by created_at desc) = 1, true, false) as is_latest_contract_for_contractor
    from {{ active_snapshot('contract_snapshot') }}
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
        fxt.conversion_date::date as created_at_fx, 
        fxt.from_currency, 
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2, 3
),

saas_pricing_input_per_contract as (
    select
        sfs.contract_id,
        sum(sfs.amount) as amount
    from {{ active_snapshot('saasfees_snapshot') }} sfs
    group by 1
),

saas_pricing_input_per_team as (
    select
        sfs.team_id,
        sum(sfs.amount) as amount
    from {{ active_snapshot('saasfees_snapshot') }} sfs
    group by 1
),

org_rev as (
    select
        r.organization_id,
        r.revenue_stream_id,
        avg(r.revenue_in_usd) as avg_revenue_in_usd
    from
        contracts_with_last_info c
        join {{ ref('dim_team') }} as ts
            on c.team_id = ts.team_id
        join {{ ref('fact_revenues') }} r
            on r.organization_id = ts.organization_id
            and iff(c.contract_type in ('eor', 'employee'), 9, 18) = r.revenue_stream_id
    where
        not exists (select 1 as v from {{ ref('fact_revenues') }} i where i.contract_id = c.contract_id)
    group by 1, 2
),

derived_pricing as (
    select
        c.contract_id,
        avg(case
                when r.revenue_date is not null then r.revenue_in_usd
                when o.organization_id is not null then o.avg_revenue_in_usd
                when c.contract_type in ('eor', 'employee') then 500
                else 49
            end
        ) as derived_pricing_amount_usd
    from
        contracts_with_last_info c
        left join {{ ref('fact_revenues') }} r
            on r.contract_id = c.contract_id
            and iff(c.contract_type in ('eor', 'employee'), 9, 18) = r.revenue_stream_id
            and r.revenue_date = (select max(revenue_date) as m from {{ ref('fact_revenues') }} i where i.contract_id = r.contract_id)
        left join {{ ref('dim_team') }} as ts
            on c.team_id = ts.team_id
        left join org_rev o
            on ts.organization_id = o.organization_id
            and iff(c.contract_type in ('eor', 'employee'), 9, 18) = o.revenue_stream_id
    group by 1
),

inv_first_last as (
    select
        contract_id,
        min(paid_at) as first_payment_at,
        max(paid_at) as last_payment_at
    from {{ active_snapshot('invoices_snapshot') }}
    where 
        status = 'paid'
        and paid_at is not null
    group by 1
),

payment_cycle_status as (
    select
        contract_id,
        due_at as next_payment_due_at,
        status as payment_cycle_status
    from {{ active_snapshot('payment_cycle_snapshot') }}
    qualify row_number() over (partition by contract_id order by created_at desc) = 1
),

last_status_change as (
    select
        s.contract_id,
        max(status_updated_at) as last_status_updated_at
    from {{ ref('fact_contract_statuses_history') }} s
    group by 1
),

start_date_buffer as (
    select
        country_code,
        start_date_buffer
    from {{ ref('dim_eor_country_data') }}
)

select
    cs.contract_id,
    cs.client_profile_id,
    cs.contractor_profile_id,
    cs.client_legal_entity_id,
    cs.creator_profile_id,
    cs.team_id,
    cs.eor_team_id,
    ts.organization_id,
    saoh.owner_id,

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
    case
        when cs.contract_type in ('payg_milestones') then 'milestone'
        when cs.contract_type in ('ongoing_time_based') then 'fixed'
        when cs.contract_type in ('pay_as_you_go_time_based', 'payg_tasks') then 'payg'
        when cs.contract_type in ('eor', 'employee') then 'eor'
        else 'other'
    end as contract_type_group,
    ifnull(
        iff(cs.contract_type in ('eor', 'employee'), bec.management_fee_usd, coalesce(spi_cs.amount, spi_ts.amount)), 
        dp.derived_pricing_amount_usd
    ) as pricing_amount_usd,
    cs.is_latest_contract_for_contractor,
    cs.completed_at,
    cs.completion_date,
    
    cs.effective_date,
    cs.client_signed_at,
    cs.contractor_signed_at,
    cs.first_sign,
    cs.status,
    iff(scs.contract_id is not null, true, ts.is_deel_shield) as is_shielded,
    
    cs.currency,
    cs.country,
    case cs.timezone
        when 'Europe/Saratov' then 'Etc/GMT-4'
        when 'Africa/Casablanca' then 'Etc/GMT-1'
        when 'Europe/Saratov' then 'Etc/GMT-4'
        when 'Asia/Atyrau' then 'Etc/GMT-5'
        when 'Asia/Qostanay' then 'Etc/GMT-6'
        when 'Asia/Yangon' then 'Asia/Rangoon'
        when 'Asia/Famagusta' then 'Asia/Nicosia'
        when 'America/Nuuk' then 'America/Godthab'
        when 'America/Punta_Arenas' then 'America/Santiago'
        else cs.timezone
    end as timezone,
    
    cs.termination_notice_date,
    cs.termination_notice_days,
    
    cs.withholding_tax_percentage,
    cs.invited_client_email,
    cs.note,
    cs.who_reports,
    cs.approves,
    
    cs.invited_contractor_email,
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

    iff(cs.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')
        and cs.completed_at is null
        and cs.client_signed_at is not null
        and cs.contractor_signed_at is not null, true, false) as is_active_now,
    cs.data,
    cs.created_at,
    cs.updated_at,
    i.first_payment_at,
    i.last_payment_at,
    case
        when i.contract_id is null then 'no_payment'
        when date_trunc('month', i.first_payment_at) = date_trunc('month', current_date) then 'new'
        else 'renewal'
    end as new_or_renewal_payment,
    case 
        when cs.termination_notice_days = 0 then '1. 0'
        when cs.termination_notice_days <= 9 then '2. 1-9'
        when cs.termination_notice_days >= 10 then '3. 10+'
    end as termination_notice_days_group,
    case
        when cs.client_signed_at is not null 
            and cs.contractor_signed_at is not null 
            then datediff('day', cs.created_at, greatest(cs.client_signed_at, cs.contractor_signed_at))
    end as time_to_countersign,
    case
        when datediff('day', current_timestamp(), cs.effective_date) >= 0 then datediff('day', current_timestamp(), cs.effective_date)
    end as days_to_start,
    case
        when datediff('day', current_timestamp(), cs.effective_date) between 0 and 1 then 'a) Starting in 1 day'
        when datediff('day', current_timestamp(), cs.effective_date) between 2 and 3 then 'b) Starting in 3 days'
        when datediff('day', current_timestamp(), cs.effective_date) between 4 and 5 then 'c) Starting in 5 days'
        when datediff('day', current_timestamp(), cs.effective_date) between 6 and 10 then 'd) Starting in 10 days'
        when datediff('day', current_timestamp(), cs.effective_date) > 10 then 'e) Starting after 10 days'
    end as days_to_start_bucket,
    pc.next_payment_due_at,
    pc.payment_cycle_status,
    case
        when datediff('day',cs.created_at,current_date()) > 30 then ' 30 days +'
        else to_char(cs.created_at,'yyyy-mm-dd')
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
    case 
        when (ws.rate / fxcs.rate) * month_scaling * 12 < ((smn.d1 / fxsmn.rate) / fxsmn.rate) then 0
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d1 / fxsmn.rate) + (((smn.d9 / fxsmn.rate) - (smn.d1 / fxsmn.rate)) / 10) then 1
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d1 / fxsmn.rate) + (2 * ((smn.d9 / fxsmn.rate) - (smn.d1 / fxsmn.rate)) / 10) then 2
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d1 / fxsmn.rate) + (4 * ((smn.d9 / fxsmn.rate) - (smn.d1 / fxsmn.rate)) / 10) then 4
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d1 / fxsmn.rate) + (5 * ((smn.d9 / fxsmn.rate) - (smn.d1 / fxsmn.rate)) / 10) then 5
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d1 / fxsmn.rate) + (6 * ((smn.d9 / fxsmn.rate) - (smn.d1 / fxsmn.rate)) / 10) then 6
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d1 / fxsmn.rate) + (7 * ((smn.d9 / fxsmn.rate) - (smn.d1 / fxsmn.rate)) / 10) then 7
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d1 / fxsmn.rate) + (8 * ((smn.d9 / fxsmn.rate) - (smn.d1 / fxsmn.rate)) / 10) then 8
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d1 / fxsmn.rate) + (9 * ((smn.d9 / fxsmn.rate) - (smn.d1 / fxsmn.rate)) / 10) then 9
        when (ws.rate / fxcs.rate) * month_scaling * 12 <= (smn.d9 / fxsmn.rate) then 10
        when (ws.rate / fxcs.rate) * month_scaling * 12 > (smn.d9 / fxsmn.rate) then 11
    end as salary_histogram_bucket,
    lsc.last_status_updated_at,
    sdb.start_date_buffer as eor_start_date_buffer
from 
    contracts_with_last_info as cs
    left join {{ ref('dim_team') }} as ts
        on cs.team_id = ts.team_id
    left join {{ ref('base_eor_contracts') }} as bec
        on bec.contract_id = cs.contract_id
    left join inv_first_last as i
        on cs.contract_id = i.contract_id
    left join payment_cycle_status as pc
        on cs.contract_id = pc.contract_id
    left join {{ active_snapshot('seniority_snapshot') }} as ss
        on cs.seniority_id = ss.seniority_id
    left join update_of_contractor_signed_date uocsd
        on uocsd.contract_id = cs.contract_id
    left join saas_pricing_input_per_contract as spi_cs
        on spi_cs.contract_id = cs.contract_id
    left join saas_pricing_input_per_team as spi_ts
        on spi_ts.team_id = cs.team_id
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
    left join {{ active_snapshot('work_statements_snapshot') }} as ws
        on ws.contract_id = cs.contract_id
        and ws.status = 'active'
    left join conversion fxcs
        on fxcs.to_currency = cs.currency
        and fxcs.created_at_fx = cs.created_at::date
    left join conversion fxsmn
        on fxsmn.to_currency = smn.currency
        and fxsmn.created_at_fx = '2021-11-29'
    left join {{ ref('sf_account_owner_history') }} as saoh
        on ts.organization_id = saoh.organization_id
        and iff(cs.contract_type = 'eor',coalesce(bec.first_deposit_paid_at::date, cs.effective_date::date), cs.effective_date::date) = saoh.date
    left join derived_pricing dp
        on cs.contract_id = dp.contract_id
    left join last_status_change lsc
        on lsc.contract_id = cs.contract_id
    left join {{ active_snapshot('shielded_contracts_snapshot') }} scs
        on scs.contract_id = cs.contract_id
    left join start_date_buffer sdb
        on sdb.country_code = cs.country
        and cs.contract_type in ('eor', 'employee')
