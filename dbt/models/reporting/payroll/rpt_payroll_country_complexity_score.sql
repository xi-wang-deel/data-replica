-- rpt_payroll_country_complexity_score.sql

{{
    config(
        materialized = 'table',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = 'payroll',
        unique_key = 'country_code',
        tags = ['bi_daily']
    )
}}

with get_first_approval_date_by_country as (
    select
        c.legal_entity_id,
        a.country_code,
        a.first_regular_payroll_approved_at,
        sum(a.count_active_gp_contracts) as count_active_gp_contracts
    from {{ ref('dim_gp_entities') }} as a
        left join {{ ref('dim_legal_entity') }} as b on a.payroll_legal_entity_id = b.legal_entity_id
        left join {{ ref('dim_signup_and_onboarding_entities') }} as c on a.payroll_legal_entity_id = c.legal_entity_id
    where
        a.first_regular_payroll_approved_at is not null
        and b.registration_status = 'READY'
        and b.archived_at is null
        and b.payroll_type = 'GP'
        and c.legal_entity_id is not null
    group by 1, 2, 3
    having sum(a.count_active_gp_contracts) > 0
),

get_count_and_first_date_by_country as (
    select
        country_code,
        count(distinct legal_entity_id) as number_of_entities,
        min(first_regular_payroll_approved_at) as first_regular_approved_payroll
    from get_first_approval_date_by_country
    group by 1
),

get_tenure_in_month as (
    select
        country_code,
        number_of_entities,
        datediff('month', first_regular_approved_payroll::date, current_date()) as tenure_in_month
    from get_count_and_first_date_by_country
),

get_percent_ranking as (
    select
        country_code,
        number_of_entities,
        percent_rank() over (order by number_of_entities) as n_entities_ranking,
        tenure_in_month,
        percent_rank() over (order by tenure_in_month) as tenure_month_ranking
    from get_tenure_in_month
),
final AS (
    select
        a.country_code,
        a.tenure_in_month,
        a.tenure_month_ranking,
        case
            when a.tenure_month_ranking <= 0.2 then 5
            when a.tenure_month_ranking <= 0.4 then 4
            when a.tenure_month_ranking <= 0.6 then 3
            when a.tenure_month_ranking <= 0.8 then 2
            else 1
        end as country_tenure,
        a.number_of_entities,
        a.n_entities_ranking,
        case
            when a.number_of_entities <= 5 then 3
            when a.n_entities_ranking <= 0.2 then 5
            when a.n_entities_ranking <= 0.4 then 4
            when a.n_entities_ranking <= 0.6 then 3
            when a.n_entities_ranking <= 0.8 then 2
            else 1
        end as country_scale_complexity,
       COALESCE(b.external_benchmarks, 3) as external_benchmarks,
       COALESCE(b.combined_lead_score, 3) as combined_lead_score,
    from get_percent_ranking as a
    left join {{ ref('payroll_company_complexity_score') }} as b on a.country_code = b.country_code
)
select *
from final
