-- int_organization_zd_tickets_daily.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with nps_scores as (
    select *
    from {{ ref('int_simplesat__hrx_nps_surveys') }}
),

nps_metrics_monthly as (
    select
        date_trunc(month, created::date) as reporting_month,
        organization_id,
        coalesce(primary_product_code, 'no_primary_product_code_attributed') as primary_product_code,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit,
        sum(rating) as nps_rating_total,
        count(distinct survey_id) as surveys_completed,
        count(id) as questions_answered,
        count(case when sentiment = 'positive' then id end) as questions_answered_good,
        count(case when sentiment = 'negative' then id end) as questions_answered_bad,
        count(case when sentiment = 'neutral' then id end) as questions_answered_neutral

    from nps_scores

    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        nps_rating_total,
        surveys_completed as nps_surveys_completed,
        questions_answered as nps_questions_answered,
        questions_answered_good as nps_questions_answered_good,
        questions_answered_bad as nps_questions_answered_bad,
        questions_answered_neutral as nps_questions_answered_neutral
    from nps_metrics_monthly
)

select *
from final
