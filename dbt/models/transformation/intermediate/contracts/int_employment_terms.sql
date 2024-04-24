-- int_employment_terms.sql

{{
 config(
   materialized = 'table',
   unique_key = 'employment_id',
   schema = 'contracts',
   tags = ['hourly']
 )
}}

/*
    CTEs with employment data
 */

with hris_employments as ( --one row per contract / hris_employment_id
    select
        he.hris_employment_id,
        he.hris_profile_id,
        he.contract_oid,
        he.team_id,
        he.client_legal_entity_id,
        he.job_title,
        he.hiring_status,
        he.name,
        he.state,
        he.country,
        hc.scale,
        hc.currency,
        hc.rate,
        he.is_primary,
        he.start_date,
        he.completion_date as expected_end_date

    from {{ ref('stg_deel_public__hris_employments') }} as he
        left join {{ ref('stg_deel_public__hris_compensations') }} as hc
            on he.hris_employment_id = hc.hris_employment_id
),

employment_terms as (  --add all employment terms for the same EOR/GP/PEO contract to track them in the same int model
    select
        et.employment_terms_id,
        e.contract_oid,
        e.employment_country,
        e.employment_state,
        et.job_title,
        et.scope,
        lower(et.status) as employment_term_status,
        -- putting scale in the same words of scale in public.hris_compensations
        case
            when et.scale = 'WEEK' then 'weekly'
            when et.scale = 'MONTH' then 'monthly'
            when et.scale = 'TWO_WEEK' then 'biweekly'
            when et.scale = 'BI_MONTHLY' then 'semimonthly'
            when et.scale = 'HOUR' then 'hourly'
            when et.scale = 'DAY' then 'daily'
            when et.scale = 'YEAR' then 'annual'
        end as scale,
        et.pay_currency,
        et.rate,
        et.start_date,
        et.end_date as expected_end_date,
        et.effective_date as employment_term_effective_date
    from {{ ref('stg_deel_employment__employments') }} as e
        left join {{ ref('stg_deel_employment__employment_terms') }} as et
            on e.employment_id = et.employment_id
),

ic_details as ( --add all employment terms for the same IC contract to track them in the same int model
    select
        ws.work_statement_id::string as work_statement_id,
        c.contract_oid,
        ws.scope,
        ws.status,
        ws.currency,
        ws.rate,
        ws.scale,
        ws.cycle_scale,
        ws.job_title_name as job_title,
        to_timestamp_ntz(ws.completion_date)::date as expected_end_date,
        ws.effective_plain_date
    from {{ ref('int_work_statements') }} as ws
        left join {{ ref('stg_deel_public__contract') }} as c
            on ws.contract_id = c.contract_id
    where c.contract_type_main = 'ic'
),

historical_hris_employments as ( --multiples rows per contract, one for each employment term
    select
        h.hris_employment_id,
        h.hris_profile_id,
        h.contract_oid,
        c.contract_type,
        c.contract_type_main,
        h.client_legal_entity_id,
        h.team_id,
        h.hiring_status,
        h.name,
        h.is_primary,
        i.cycle_scale,
        e.employment_terms_id,
        i.work_statement_id,
        coalesce(e.employment_term_effective_date, i.effective_plain_date) as employment_term_effective_date,
        coalesce(e.scope, i.scope) as scope,
        coalesce(e.job_title, i.job_title, h.job_title) as job_title,
        coalesce(e.employment_state, h.state) as state,
        coalesce(e.employment_country, h.country) as country,
        coalesce(e.scale, i.scale, h.scale) as compensation_scale,
        coalesce(e.pay_currency, i.currency, h.currency) as pay_currency,
        round(coalesce(e.rate, i.rate, h.rate), 2) as compensation_rate,
        coalesce(e.start_date, h.start_date) as start_date,
        coalesce(e.expected_end_date, i.expected_end_date, h.expected_end_date, c.completion_date::date) as expected_end_date,
        coalesce(e.employment_term_status, i.status, 'active') as employment_term_status,
        c.completed_at::date as actual_end_date,
        compensation_scale = 'hourly' as is_hourly_compensation
    from hris_employments as h
        inner join {{ ref('stg_deel_public__contract') }} as c
            on h.contract_oid = c.contract_oid
        left join employment_terms as e
            on h.contract_oid = e.contract_oid
        left join ic_details as i
            on h.contract_oid = i.contract_oid
),

employment_final as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['hris_employment_id', 'employment_terms_id', 'work_statement_id']) }} as unique_key
    from historical_hris_employments
),

/*
    CTEs for annualized compensation/salary in local
 */

annualized_comp as (
    select
        unique_key,
        case
            when (compensation_scale = 'biweekly' or compensation_scale = 'semimonthly') then round(52.143 * 2 * compensation_rate, 2) --1y= 52.143 weeks x 2
            when compensation_scale = 'daily' then round(260 * compensation_rate, 2) --1y= 260 working days excluding public holidays
            when compensation_scale = 'monthly' then round(12 * compensation_rate, 2) --1y= 12 months
            when compensation_scale = 'weekly' then round(52.143 * compensation_rate, 2) --1y= 52.143 weeks
            when compensation_scale = 'annual' then compensation_rate
            when compensation_scale = 'hourly' and contract_type = 'ongoing_time_based' --ongoing_time_based contract type has a fixed rate based in cycle_scale instead of the compensation_scale
                then
                    case
                        when (cycle_scale = 'biweekly' or cycle_scale = 'semimonthly') then round(52.143 * 2 * compensation_rate, 2)
                        when cycle_scale = 'monthly' then round(12 * compensation_rate, 2)
                    end --custom scale
        end as annualized_compensation_estimated

    from employment_final
),

/*
    CTEs for compensation/salary in USD
 */

usd_comp as (
    select
        e.unique_key,
        round(e.compensation_rate / fx_t.fx_rate, 2) as compensation_rate_usd,
        round(a.annualized_compensation_estimated / fx_t.fx_rate, 2) as annualized_compensation_estimated_usd

    from employment_final as e
        left join annualized_comp as a
            on e.unique_key = a.unique_key
        left join {{ ref('int_forex') }} as fx_t
            on
                current_date() = fx_t.conversion_date
                and e.pay_currency = fx_t.to_currency
),

final as (
    select
        -- IDs
        employment.unique_key,
        employment.hris_employment_id,
        employment.hris_profile_id,
        employment.employment_terms_id,
        employment.work_statement_id,
        employment.contract_oid,
        employment.client_legal_entity_id,
        employment.team_id,

        -- Strings
        employment.contract_type,
        employment.contract_type_main,
        employment.hiring_status,
        employment.employment_term_status,
        employment.name,
        employment.scope,
        employment.job_title,
        employment.state,
        employment.country,
        employment.compensation_scale,
        employment.pay_currency,

        -- Numerics
        employment.compensation_rate,
        ac.annualized_compensation_estimated,
        usd_comp.compensation_rate_usd,
        usd_comp.annualized_compensation_estimated_usd,

        -- Booleans
        employment.is_primary,
        employment.is_hourly_compensation,
        employment.employment_term_status = 'active' as is_active_employment_term,

        -- Dates
        employment.start_date,
        coalesce(employment.actual_end_date, employment.expected_end_date) as end_date,
        employment.employment_term_effective_date

    from employment_final as employment
        left join annualized_comp as ac
            on employment.unique_key = ac.unique_key
        left join usd_comp
            on employment.unique_key = usd_comp.unique_key
)

select *
from final
