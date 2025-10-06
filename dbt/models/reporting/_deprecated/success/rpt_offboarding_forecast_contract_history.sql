-- rpt_offboarding_forecast_contract_history.sql

-- this will be on daily tag for temporarily (~ 1 week)
{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'success',
    tags = ['daily'],
    enabled = false
) }}

with
int_churn_and_retention as (select * from {{ ref('int_churn_and_retention') }}),

dim_date as (select * from {{ ref('dim_date') }}),

dim_contracts as (select * from {{ ref('dim_contracts') }}),

dim_organization as (select * from {{ ref('dim_organization') }}),

dim_eor_contracts as (select * from {{ ref('dim_eor_contracts') }}),

int_amplitude_events as (select * from {{ ref('int_amplitude_events') }}),

fact_invoices as (select * from {{ ref('base_invoices') }}),

fact_revenue as (select * from {{ ref('fact_revenues') }}),

simplesat_hrx_nps_surveys as (select * from {{ ref('simplesat_hrx_nps_surveys') }}),

fact_contracts_activity as (select * from {{ ref('fact_contracts_activity') }} where is_active_on_date = true),

csat_typeform as (select * from {{ ref('csat_typeform') }}),

int_jira_deel__issues as (select * from {{ ref('int_jira_deel__issues') }}),

stg_deel_wiki__conversation_content as (select * from {{ ref('stg_deel_wiki__conversation_content') }}),

stg_deel_wiki__conversations as (select * from {{ ref('stg_deel_wiki__conversations') }}),

int_contract_terminations as (select * from {{ ref('int_contract_terminations') }}),

/*
=======================================================================================================
Construct Base Weekly Contract level table
=======================================================================================================
*/

revenue_churn as ( -- Gets churned contracts
    select
        analysed_month,
        organization_id,
        contract_id,
        is_contract_churn_final
    from int_churn_and_retention
    where is_contract_churn_final = true
),

agg_contract_end_and_churn as ( -- Gets all contracts
    select
        c.organization_id,
        c.contract_id,
        c.contract_oid,
        c.effective_date::date as contract_effective_date,
        c.deactivated_at::date as contract_deactivated_date,
        ec.termination_requested_at::date as contract_termination_requested_date,
        dateadd('month', -1, rc.analysed_month) as revenue_churn_month -- Takes first day of previous month given we take 2 months to assign revenue based churn
    from dim_contracts as c
        left join revenue_churn as rc
            on
                c.contract_id = rc.contract_id
                and c.organization_id = rc.organization_id
        left join dim_eor_contracts as ec
            on c.contract_id = ec.contract_id
    where
        c.contract_type_main in ('ic', 'eor')
        and c.organization_id is not null
),

target_label as ( -- Assigns the offboarding date for each contract
    select
        organization_id,
        contract_id,
        contract_oid,
        contract_effective_date,
        contract_termination_requested_date,
        iff(
            contract_deactivated_date is null or revenue_churn_month is null,
            coalesce(contract_deactivated_date, revenue_churn_month),
            least(contract_deactivated_date, revenue_churn_month)
        ) as offboarding_date  --we take min as we'd like to know as soon as this contract is dead
    from agg_contract_end_and_churn
),

spine as ( -- Joins contracts to a weekly spine from effective date until offboarding date or current date if not churned
    select distinct
        date_trunc('week', d.date) as analyzed_week,
        t.organization_id,
        t.contract_id,
        t.contract_oid,
        coalesce(
            (date_trunc('week', t.offboarding_date) between analyzed_week and dateadd('day', 27, analyzed_week)),
            false
        ) as is_offboarded,
        coalesce(
            (date_trunc('week', t.contract_termination_requested_date) between analyzed_week and dateadd('day', 27, analyzed_week)),
            false
        ) as is_terminated
    from target_label as t
        inner join dim_date as d
    where
        d.date between t.contract_effective_date and coalesce(t.offboarding_date, current_date)
        and d.date >= '2022-07-01' -- Limits the amount of observation we'll use
),

/*
=======================================================================================================
Create the Contract level features CTEs
=======================================================================================================
*/

--------------------------------------------
-- [CONTRACT LEVEL] CONTRACT ATTRIBUTES
contract_attributes as ( -- Get Dim Contract attributes
    select
        contract_id,
        contract_type_main,
        contract_type_group,
        contract_type,
        contract_country as country,
        effective_date::date as effective_date,
        coalesce((hiring_objective = 'TEMP_EOR_OPENING_ENTITY'), false) as is_temp_eor_hire,
        job_title_group,
        deactivated_at::date as deactivation_date
    from dim_contracts
),

--------------------------------------------
-- [CONTRACT LEVEL] OFFBOARDING CALCULATOR & REQUEST
contract_client_termination_events as ( -- Get platform events related to termination
    select
        organization_id,
        contract_oid,
        event_at::date as event_date,
        dateadd('week', 1, date_trunc('week', event_at::date)) as event_week,
        boolor_agg(event_type = 'Offboarding Calculator - Start Cost Estimate') as has_used_offboarding_cost_estimate,
        boolor_agg(event_type = 'Client Triggered Termination - Try Ending Assistant') as has_used_ending_assistant
    from int_amplitude_events
    where event_type in ('Offboarding Calculator - Start Cost Estimate', 'Client Triggered Termination - Try Ending Assistant')
    group by all
),

contract_client_termination_events_features as ( -- join on day spine to create features
    select
        s.analyzed_week,
        cte.organization_id,
        cte.contract_oid,
        boolor_agg(cte.has_used_offboarding_cost_estimate and cte.event_date >= dateadd('week', -1, s.analyzed_week))
            as has_used_offboarding_cost_estimate_last_week,
        boolor_agg(cte.has_used_offboarding_cost_estimate and cte.event_date >= dateadd('day', -30, s.analyzed_week))
            as has_used_offboarding_cost_estimate_last_30_days,
        boolor_agg(cte.has_used_ending_assistant and cte.event_date >= dateadd('week', -1, s.analyzed_week)) as has_used_ending_assistant_last_week,
        boolor_agg(cte.has_used_ending_assistant and cte.event_date >= dateadd('day', -30, s.analyzed_week)) as has_used_ending_assistant_last_30_days
    from spine as s
        left join contract_client_termination_events as cte
            on
                s.organization_id = cte.organization_id
                and s.analyzed_week >= cte.event_week
    group by all
),

--------------------------------------------
-- [CONTRACT LEVEL] INVOICES
contract_invoices as ( -- Get a snapshot of every issued invoice per contract at the time of the analyzed_week date
    select
        s.analyzed_week,
        i.contract_id,
        i.invoice_id,
        i.issued_at,
        i.due_date,
        i.paid_at,
        i.amount_usd,
        (i.due_date < s.analyzed_week and (i.paid_at is null or i.paid_at > s.analyzed_week)) as is_overdue,
        (iff(i.paid_at::date > s.analyzed_week, s.analyzed_week, i.paid_at::date) > i.due_date::date) as is_paid_overdue,
        datediff('day', i.due_date, coalesce(iff(i.paid_at::date > s.analyzed_week, null, i.paid_at::date), s.analyzed_week)) as diff_days_paid,
        rank() over (partition by i.contract_id, s.analyzed_week order by i.issued_at desc) as rank_latest_invoices
    from spine as s
        left join fact_invoices as i
            on s.contract_id = i.contract_id
    where
        i.issued_at::date <= s.analyzed_week
        and i.contract_id > 0
        and i.status in ('open', 'processing', 'pending', 'paid')
        and i.type not in ('CREDIT_NOTE', 'REFUND_STATEMENT')
),

contract_invoice_features as ( -- Calculates invoices related features
    select
        analyzed_week,
        contract_id,
        coalesce(boolor_agg(is_overdue), false) as has_overdue_invoices,
        sum(iff(is_overdue, amount_usd, 0)) as amount_overdue,
        coalesce(max(iff(is_overdue, diff_days_paid, null)), 0) as max_days_overdue,
        sum(iff(coalesce(rank_latest_invoices <= 6, false), (is_paid_overdue or is_overdue)::int, 0)) as past_invoices_paid_overdue,
        coalesce(avg(iff((is_paid_overdue or is_overdue), diff_days_paid, null)), 0) as avg_days_overdue
    from contract_invoices
    group by all
),

--------------------------------------------
-- [CONTRACT LEVEL] NPS
contract_nps as ( -- Gets a snapshot of every submitted NPS survey per contract at the time of the analyzed_week date
    select
        s.analyzed_week,
        n.contract_id,
        n.survey_id,
        n.created::date as survey_date,
        n.rating,
        iff(n.created is not null, true, false) as has_nps_response,
        rank() over (partition by s.analyzed_week, n.contract_id order by n.created desc) as rank_surveys
    from spine as s
        left join simplesat_hrx_nps_surveys as n
            on s.contract_id = n.contract_id
    where n.created::date <= s.analyzed_week
),

contract_nps_features as ( -- Calculates NPS related features
    select
        analyzed_week,
        contract_id,
        boolor_agg(has_nps_response) as has_nps_response,
        avg(iff(rank_surveys = 1, rating, null)) as latest_rating,
        avg(iff(survey_date >= dateadd('month', -3, analyzed_week), rating, null)) as avg_rating_last_3_months,
        datediff('day', max(survey_date), analyzed_week) as days_since_last_survey
    from contract_nps
    group by all
),

--------------------------------------------
-- [CONTRACT LEVEL] PAYABLE CONTRACT
contract_payable as ( -- Defines wether a contract is payable at that given time or not
    select
        contract_id,
        contract_month,
        is_payable,
        lag(is_payable, 1) over (partition by contract_id order by contract_month) as is_payable_last_month
    from (
        select
            contract_id,
            date_trunc('month', date) as contract_month,
            boolor_agg(ic_is_contract_payable_current_month) as is_payable
        from fact_contracts_activity
        group by all
    )
),

--------------------------------------------
-- [CONTRACT LEVEL] TERMINATION REQUEST
contract_termination_request as (
    select
        s.analyzed_week,
        c.contract_id,
        true as is_termination_requested,
        c.termination_reason,
        datediff('day', c.termination_created_at::date, s.analyzed_week) as days_since_termination_request,
        datediff('day', s.analyzed_week, c.termination_end_date::date) as days_to_termination_date
    from spine as s
        left join int_contract_terminations as c
            on s.contract_id = c.contract_id
    where c.termination_created_at::date <= s.analyzed_week
),

/*
=======================================================================================================
Create the Legal Entity & Organization level features CTEs
=======================================================================================================
*/

--------------------------------------------
-- [ORGANIZATION LEVEL] ATTRIBUTES
organization_attributes as ( -- Get organization specific attributes
    select
        organization_id,
        company_segment,
        eor_contracts_count,
        noneor_contracts_count,
        case
            when account_csm_segment ilike '%l1%' then 'L1'
            when account_csm_segment ilike '%l2%' then 'L2'
            when account_csm_segment ilike '%l3%' then 'L3'
            when account_csm_segment ilike 'SMB - Scale' then 'L3'
            when account_csm_segment ilike 'SMB - Pooled Scale' then 'L4'
        end as revenue_segment,
        billing_country_code,
        industry,
        first_payment_date
    from dim_organization
),

--------------------------------------------
-- [ORGANIZATION LEVEL] EOR FEES
organization_eor_fees_by_country as ( -- Get monthly and annual EOR fees per entity
    select
        revenue_month,
        organization_id,
        country,
        monthly_eor_fee,
        lag(monthly_eor_fee, 3, 0) over (partition by organization_id, country order by revenue_month) as monthly_eor_fee_lag3,
        sum(monthly_eor_fee)
            over (partition by organization_id, country order by revenue_month rows between 11 preceding and current row)
            as eor_12_month_fee
    from (
        select
            date_trunc('month', r.revenue_date) as revenue_month,
            r.organization_id,
            c.country,
            sum(r.revenue_in_usd) as monthly_eor_fee
        from fact_revenue as r
            left join dim_contracts as c
                on r.contract_id = c.contract_id
        where r.new_revenue_stream = 'EOR Monthly Fee'
        group by all
    )
),

--------------------------------------------
-- [ORGANIZATION LEVEL] TERMINATIONS
organization_terminations as ( -- Gets number of terminations and resignations on organization level
    select distinct
        s.analyzed_week,
        c.organization_id,
        c.termination_termination_id as termination_id,
        c.termination_requested_at::date as termination_date,
        c.termination_type
    from spine as s
        left join dim_eor_contracts as c
            on s.organization_id = c.organization_id
    where
        c.termination_type in ('TERMINATION', 'RESIGNATION')
        and c.termination_requested_at::date <= s.analyzed_week
),

organization_terminations_features as (
    select
        analyzed_week,
        organization_id,
        count(distinct iff(termination_type = 'TERMINATION', termination_id, null)) as total_terminations,
        count(distinct iff(termination_type = 'TERMINATION' and termination_date >= dateadd('day', -30, analyzed_week), termination_id, null))
            as last_30days_terminations,
        count(distinct iff(termination_type = 'TERMINATION' and termination_date >= dateadd('day', -90, analyzed_week), termination_id, null))
            as last_90days_terminations,
        count(distinct iff(termination_type = 'RESIGNATION', termination_id, null)) as total_resignations,
        count(distinct iff(termination_type = 'RESIGNATION' and termination_date >= dateadd('day', -30, analyzed_week), termination_id, null))
            as last_30days_resignations,
        count(distinct iff(termination_type = 'RESIGNATION' and termination_date >= dateadd('day', -90, analyzed_week), termination_id, null))
            as last_90days_resignations
    from organization_terminations
    group by all
),

--------------------------------------------
-- [ORGANIZATION LEVEL] NON PAYABLE CONTRACTS
organization_non_payable_contracts as ( -- gets number of non-payable IC contracts on org level
    select
        organization_id,
        date_trunc('month', date) as contract_month,
        count(distinct contract_id) as non_payable_contracts
    from fact_contracts_activity
    where
        not ic_is_contract_payable_current_month
        and contract_type_main = 'ic'
    group by all
),

--------------------------------------------
-- [ORGANIZATION LEVEL] FAQ PAGE VISIT
organization_faq_page_visit as ( -- Get platform events related to termination
    select
        organization_id,
        event_at::date as event_date,
        dateadd('week', 1, date_trunc('week', event_at::date)) as event_week,
        true as is_faq_page_visited
    from int_amplitude_events
    where
        (
            event_type like 'FAQ%'
            and (lower(article_name) like '%termination%' or lower(article_name) like '%terminate%' or lower(article_name) like '%offboarding%')
        )
    group by all
),

organization_faq_page_visit_features as ( -- join on day spine to create features
    select
        s.analyzed_week,
        fp.organization_id,
        boolor_agg(fp.is_faq_page_visited and fp.event_date >= dateadd('week', -1, s.analyzed_week)) as is_faq_page_visited_last_week,
        boolor_agg(fp.is_faq_page_visited and fp.event_date >= dateadd('day', -30, s.analyzed_week)) as is_faq_page_visited_last_30_days
    from spine as s
        left join organization_faq_page_visit as fp
            on
                s.organization_id = fp.organization_id
                and s.analyzed_week >= fp.event_week
    group by all
),

--------------------------------------------
-- [ORGANIZATION LEVEL] CSAT
organization_csat as (
    select
        survey_id,
        submitted_at,
        date_trunc('week', submitted_at::date) as survey_week,
        organization_id,
        iff(submitted_at is not null, true, false) as has_csat_response,
        sum(iff(question_id in ('f3VMW8jTgp2X', 'vqwz8NfBUhnE', 'umvmvDM2yA1s', 'JiPLxZCWthEX', '6xLN1MU0KkMW'), answer_value, null)) as csat_rate
    from csat_typeform
    where organization_id is not null
    group by all
    having csat_rate is not null
),

organization_csat_spine as (
    select distinct
        s.analyzed_week,
        c.organization_id,
        first_value(c.csat_rate) over (partition by c.organization_id, s.analyzed_week order by c.submitted_at desc) as latest_csat,
        c.survey_id,
        c.submitted_at,
        c.csat_rate,
        c.has_csat_response
    from spine as s
        left join organization_csat as c
            on s.organization_id = c.organization_id
    where c.submitted_at::date <= s.analyzed_week
),

organization_csat_features as (
    select
        analyzed_week,
        organization_id,
        boolor_agg(has_csat_response) as has_csat_response,
        max(latest_csat) as latest_csat,
        avg(csat_rate) as lifetime_avg_csat,
        avg(iff(submitted_at::date >= dateadd('day', -30, analyzed_week), csat_rate, null)) as avg_last_30day_csat
    from organization_csat_spine
    group by all
),

--------------------------------------------
-- [ORGANIZATION LEVEL] ESCALATIONS
organization_escalations as (
    select distinct
        s.analyzed_week,
        j.opsf_org_id as organization_id,
        j.issue_id,
        j.created_at,
        j.priority,
        iff(j.created_at is not null, true, false) as has_escalations,
        (j.resolution is null and j.resolved_at is null) as is_open,
        iff((j.resolution is null and j.resolved_at is null), datediff('day', j.created_at, s.analyzed_week), null) as days_open,
        datediff('day', j.created_at, j.resolved_at) as days_to_resolution
    from spine as s
        left join int_jira_deel__issues as j
            on s.organization_id = j.opsf_org_id
    where j.created_at::date <= s.analyzed_week
),

organization_escalations_features as (
    select
        analyzed_week,
        organization_id,
        boolor_agg(has_escalations) as has_escalations,
        count(distinct iff(is_open, issue_id, null)) as open_escalations,
        count(distinct iff(is_open and priority = 'High', issue_id, null)) as high_priority_open_escalations,
        count(distinct issue_id) as total_lifetime_escalations,
        count(distinct iff(created_at::date >= dateadd('day', -30, analyzed_week), issue_id, null)) as total_last_30day_escalations,
        max(days_open) as max_days_open,
        avg(days_to_resolution) as avg_lifetime_days_to_resolution,
        avg(iff(created_at::date >= dateadd('day', -90, analyzed_week), days_to_resolution, null)) as avg_last_90day_days_to_resolution
    from organization_escalations
    group by all
),

--------------------------------------------
-- [ORGANIZATION LEVEL] DEEL AI TERMINATION QUESTIONS
organization_deel_ai_termination as ( -- Gets organizations that had asked termination related questions in Deel AI
    select
        cc.created_at::date as event_date,
        co.organization_id,
        cc.conversation_id,
        cc.conversation_content_id
    from stg_deel_wiki__conversation_content as cc
        left join stg_deel_wiki__conversations as co
            on cc.conversation_id = co.conversation_id
        left join dim_organization as do
            on co.organization_id = do.organization_id
    where
        lower(cc.question) like any ('%termination%', '%dismissal%', '%resignation%', '%rescission%', '%cancellation%')
        and co.worker_type = 'client'
    group by all
),

organization_deel_ai_termination_features as (
    select
        dateadd('week', 1, s.analyzed_week) as analyzed_week,
        d.organization_id,
        count(distinct iff(d.event_date >= dateadd('week', -1, s.analyzed_week), d.conversation_id, null)) as conversations_last_week,
        count(distinct iff(d.event_date >= dateadd('day', -30, s.analyzed_week), d.conversation_id, null)) as conversations_30_days,
        count(distinct iff(d.event_date >= dateadd('week', -1, s.analyzed_week), d.conversation_content_id, null)) as questions_last_week,
        count(distinct iff(d.event_date >= dateadd('day', -30, s.analyzed_week), d.conversation_content_id, null)) as questions_30_days
    from spine as s
        left join organization_deel_ai_termination as d
            on
                s.organization_id = d.organization_id
                and s.analyzed_week >= d.event_date
    group by all
),

/*
=======================================================================================================
Consolidates final CTEs
=======================================================================================================
*/

consolidated as ( -- Consolidates the final table with dimensions, label and features
    select
        -- Label
        s.is_offboarded,
        s.is_terminated,
        (s.is_offboarded::boolean and (row_number() over (partition by s.contract_id, s.is_offboarded order by s.analyzed_week) = 1))
            as is_first_true,

        -- Dimensions
        s.analyzed_week,
        s.organization_id,
        s.contract_id,
        c.country as country_code,

        -- Strings
        -- Contract
        c.contract_type_main,
        c.contract_type_group,
        c.contract_type,
        c.job_title_group as contract_job_title_group,
        tr.termination_reason as contract_termination_reason,
        -- Organization
        o.eor_contracts_count as organization_eor_contracts_count,
        o.noneor_contracts_count as organization_noneor_contracts_count,
        o.billing_country_code as organization_country,
        o.company_segment as organization_size_segment,
        o.revenue_segment as organization_revenue_segment,
        o.industry as organization_industry,

        -- Boleans
        -- Contract
        c.is_temp_eor_hire as contract_is_temp_eor_hire,
        coalesce(e.has_used_offboarding_cost_estimate_last_week, false) as contract_has_used_offboarding_cost_estimate_last_week,
        coalesce(e.has_used_offboarding_cost_estimate_last_30_days, false) as contract_has_used_offboarding_cost_estimate_last_30_days,
        coalesce(e.has_used_ending_assistant_last_week, false) as contract_has_used_ending_assistant_last_week,
        coalesce(e.has_used_ending_assistant_last_30_days, false) as contract_has_used_ending_assistant_last_30_days,
        coalesce(i.has_overdue_invoices, false) as contract_has_overdue_invoices,
        p.is_payable as contract_is_payable,
        p.is_payable_last_month as contract_is_payable_last_month,
        coalesce(tr.is_termination_requested, false) as contract_is_termination_requested,
        -- Organization
        coalesce(fq.is_faq_page_visited_last_week, false) as organization_has_visited_faq_page_last_week,
        coalesce(fq.is_faq_page_visited_last_30_days, false) as organization_has_visited_faq_page_last_30_days,
        (nullif(da.conversations_last_week, 0) is not null) as organization_has_asked_deel_ai_last_week,
        (nullif(da.conversations_30_days, 0) is not null) as organization_has_asked_deel_ai_last_30days,

        -- Numbers
        -- Contract
        round(iff(datediff('day', c.effective_date, s.analyzed_week) < 0, 0, datediff('day', c.effective_date, s.analyzed_week)) / 30, 2)
            as contract_months_since_creation,
        datediff('day', s.analyzed_week, c.deactivation_date) as contract_days_to_deactivation,
        coalesce(i.amount_overdue, 0) as contract_amount_overdue,
        coalesce(i.max_days_overdue, 0) as contract_max_days_overdue,
        coalesce(i.past_invoices_paid_overdue, 0) as contract_past_invoices_paid_overdue,
        coalesce(i.avg_days_overdue, 0) as contract_avg_days_overdue,
        n.has_nps_response as contract_has_nps_response,
        n.latest_rating as contract_latest_nps_rating,
        n.avg_rating_last_3_months as contract_avg_nps_rating_last_3_months,
        n.days_since_last_survey as contract_days_since_last_nps_survey,
        tr.days_since_termination_request as contract_days_since_termination_request,
        tr.days_to_termination_date as contract_days_to_termination_date,
        -- Organization
        r.monthly_eor_fee as organization_country_last_month_eor_fee,
        r.monthly_eor_fee_lag3 as organization_country_past_3_month_eor_fee,
        r.eor_12_month_fee as organization_country_last_12_months_eor_fee,
        round(iff(datediff('day', o.first_payment_date, s.analyzed_week) < 0, 0, datediff('day', o.first_payment_date, s.analyzed_week)) / 30, 2)
            as organization_months_since_first_payment,
        coalesce(t.total_terminations, 0) as organization_total_terminations,
        coalesce(t.last_30days_terminations, 0) as organization_last_30days_terminations,
        coalesce(t.last_90days_terminations, 0) as organization_last_90days_terminations,
        coalesce(t.total_resignations, 0) as organization_total_resignations,
        coalesce(t.last_30days_resignations, 0) as organization_last_30days_resignations,
        coalesce(t.last_90days_resignations, 0) as organization_last_90days_resignations,
        pa.non_payable_contracts as organization_non_payable_contracts,
        cs.has_csat_response as organization_has_csat_response,
        cs.latest_csat as organization_latest_csat,
        cs.lifetime_avg_csat as organization_lifetime_avg_csat,
        cs.avg_last_30day_csat as organization_avg_last_30day_csat,
        es.has_escalations as organization_has_escalations,
        es.open_escalations as organization_open_escalations,
        es.high_priority_open_escalations as organization_high_priority_open_escalations,
        es.total_lifetime_escalations as organization_total_lifetime_escalations,
        es.total_last_30day_escalations as organization_total_last_30day_escalations,
        es.max_days_open as organization_escalations_max_days_open,
        es.avg_lifetime_days_to_resolution as organization_avg_lifetime_days_to_resolution,
        es.avg_last_90day_days_to_resolution as organization_avg_last_90day_days_to_resolution,
        da.conversations_last_week as organization_deel_ai_conversations_last_week,
        da.conversations_30_days as organization_deel_ai_conversations_30_days,
        da.questions_last_week as organization_deel_ai_questions_last_week,
        da.questions_30_days as organization_deel_ai_questions_30_days

    from spine as s

        left join contract_attributes as c
            on s.contract_id = c.contract_id

        left join contract_client_termination_events_features as e
            on
                s.organization_id = e.organization_id
                and s.contract_oid = e.contract_oid
                and s.analyzed_week = e.analyzed_week

        left join contract_invoice_features as i
            on
                s.analyzed_week = i.analyzed_week
                and s.contract_id = i.contract_id

        left join contract_nps_features as n
            on
                s.analyzed_week = n.analyzed_week
                and s.contract_id = n.contract_id

        left join contract_payable as p
            on
                s.contract_id = p.contract_id
                and date_trunc('month', s.analyzed_week) = p.contract_month -- This attribate is defined monthly

        left join contract_termination_request as tr
            on
                s.analyzed_week = tr.analyzed_week
                and s.contract_id = tr.contract_id

        left join organization_attributes as o
            on s.organization_id = o.organization_id

        left join organization_eor_fees_by_country as r
            on
                s.organization_id = r.organization_id
                and c.country = r.country
                and date_trunc('month', dateadd('month', -1, s.analyzed_week)) = r.revenue_month -- Gets the prior full month's fees

        left join organization_terminations_features as t
            on
                s.organization_id = t.organization_id
                and s.analyzed_week = t.analyzed_week

        left join organization_non_payable_contracts as pa
            on
                s.organization_id = pa.organization_id
                and date_trunc('month', s.analyzed_week) = pa.contract_month -- Get the analyzed week's month total number

        left join organization_faq_page_visit_features as fq
            on
                s.organization_id = fq.organization_id
                and s.analyzed_week = fq.analyzed_week

        left join organization_csat_features as cs
            on
                s.organization_id = cs.organization_id
                and s.analyzed_week = cs.analyzed_week

        left join organization_escalations_features as es
            on
                s.organization_id = es.organization_id
                and s.analyzed_week = es.analyzed_week

        left join organization_deel_ai_termination_features as da
            on
                s.organization_id = da.organization_id
                and s.analyzed_week = da.analyzed_week
        left join {{ ref('int_fake_contract_flags') }} as fc
            on s.contract_id = fc.contract_id

    where not fc.is_probable_fake_contract and not fc.is_manually_reviewed_fake_contract

),

-- Fields Spreadsheet: https://docs.google.com/spreadsheets/d/1Z5t1643s21B5beN-Mg86PyYF71NL4UMZRjvwSs1H1Qo/edit?usp=sharing
final as ( -- Reorder the model columns to match the spreadsheet order
    select
        -- primary key
        {{ dbt_utils.generate_surrogate_key(['analyzed_week', 'contract_id', 'organization_id']) }} as id,

        -- Label
        is_offboarded,
        is_terminated,
        is_first_true,

        -- Dimensions
        analyzed_week,
        organization_id,
        contract_id,
        country_code,
        contract_type_main,

        -- Features
        -- Contract Level
        -- Contract Activity
        -- String
        contract_termination_reason,
        -- Number
        contract_months_since_creation,
        contract_days_to_deactivation,
        contract_days_since_termination_request,
        contract_days_to_termination_date,
        -- Boolean
        contract_is_payable,
        contract_is_payable_last_month,
        contract_is_termination_requested,

        -- Contract Attributes
        -- String
        contract_type_group,
        contract_type,
        contract_job_title_group,
        -- Boolean
        contract_is_temp_eor_hire,

        -- Contract Invoices
        -- Number
        contract_amount_overdue,
        contract_max_days_overdue,
        contract_past_invoices_paid_overdue,
        contract_avg_days_overdue,
        -- Boolean
        contract_has_overdue_invoices,

        -- NPS
        -- Number
        contract_latest_nps_rating,
        contract_avg_nps_rating_last_3_months,
        contract_days_since_last_nps_survey,
        -- Boolean
        contract_has_nps_response,

        -- Termination Related Events
        -- Boolean
        contract_has_used_offboarding_cost_estimate_last_week,
        contract_has_used_offboarding_cost_estimate_last_30_days,
        contract_has_used_ending_assistant_last_week,
        contract_has_used_ending_assistant_last_30_days,

        -- Country Level
        -- EOR Cost
        -- Number
        organization_country_last_month_eor_fee,
        organization_country_past_3_month_eor_fee,
        organization_country_last_12_months_eor_fee,

        -- Organization Level
        -- CSAT
        -- Number
        organization_latest_csat,
        organization_lifetime_avg_csat,
        organization_avg_last_30day_csat,

        -- Boolean
        organization_has_csat_response,

        -- Escalations
        -- Number
        organization_open_escalations,
        organization_high_priority_open_escalations,
        organization_total_lifetime_escalations,
        organization_total_last_30day_escalations,
        organization_escalations_max_days_open,
        organization_avg_lifetime_days_to_resolution,
        organization_avg_last_90day_days_to_resolution,

        -- Boolean
        organization_has_escalations,

        -- Organization Activity
        -- Number
        organization_months_since_first_payment,
        organization_total_terminations,
        organization_last_30days_terminations,
        organization_last_90days_terminations,
        organization_total_resignations,
        organization_last_30days_resignations,
        organization_last_90days_resignations,
        organization_non_payable_contracts,

        -- Organization Attributes
        -- String
        organization_country,
        organization_size_segment,
        organization_revenue_segment,
        organization_industry,
        organization_eor_contracts_count,
        organization_noneor_contracts_count,

        -- Termination Related Events
        -- String
        -- Number
        organization_deel_ai_conversations_last_week,
        organization_deel_ai_conversations_30_days,
        organization_deel_ai_questions_last_week,
        organization_deel_ai_questions_30_days,
        -- Boolean
        organization_has_visited_faq_page_last_week,
        organization_has_visited_faq_page_last_30_days,
        organization_has_asked_deel_ai_last_week,
        organization_has_asked_deel_ai_last_30days
    from consolidated
)

select *
from final
