-- int_organization_zd_tickets_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily', 'core']
  )
}}

with organization_zd_tickets_daily as (
    select *
    from {{ ref('int_organization_zd_tickets_daily') }}
),

organization_zd_tickets_agg as (
    select
        date_trunc(month, reporting_date::date) as reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        sum(zd_tickets_created) as zd_tickets_created,
        sum(zd_tickets_reopened_by_end_user) as zd_tickets_reopened_by_end_user,
        sum(zd_tickets_first_escalated) as zd_tickets_first_escalated,
        sum(zd_tickets_solved) as zd_tickets_solved,
        sum(zd_tickets_first_solved) as zd_tickets_first_solved,
        sum(zd_csat_total_score) as zd_csat_total_score,
        sum(zd_tickets_with_csat) as zd_tickets_with_csat,
        sum(zd_tickets_with_positive_csat) as zd_tickets_with_positive_csat,
        sum(zd_tickets_with_neutral_csat) as zd_tickets_with_neutral_csat,
        sum(zd_tickets_with_negative_csat) as zd_tickets_with_negative_csat,
        sum(zd_frt_breaches) as zd_frt_breaches,
        sum(zd_frt_instances) as zd_frt_instances,
        sum(zd_nrt_breaches) as zd_nrt_breaches,
        sum(zd_nrt_instances) as zd_nrt_instances,
        sum(zd_trt_breaches) as zd_trt_breaches,
        sum(zd_trt_instances) as zd_trt_instances,
        sum(zd_tpt_breaches) as zd_tpt_breaches,
        sum(zd_tpt_instances) as zd_tpt_instances,
        sum(zd_total_business_seconds_used_to_fulfill_frt) as zd_total_business_seconds_used_to_fulfill_frt,
        sum(zd_total_business_seconds_used_to_fulfill_nrt) as zd_total_business_seconds_used_to_fulfill_nrt,
        sum(zd_total_business_seconds_used_to_fulfill_trt) as zd_total_business_seconds_used_to_fulfill_trt,
        sum(zd_total_business_seconds_used_to_fulfill_tpt) as zd_total_business_seconds_used_to_fulfill_tpt
    from organization_zd_tickets_daily
    group by 1, 2, 3, 4
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'organization_id', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        reporting_month,
        organization_id,
        business_unit,
        primary_product_code,
        zd_tickets_created,
        zd_tickets_first_escalated,
        zd_tickets_solved,
        zd_tickets_first_solved,
        zd_tickets_reopened_by_end_user,
        zd_csat_total_score,
        zd_tickets_with_csat as zd_csats,
        zd_tickets_with_positive_csat as zd_positive_csats,
        zd_tickets_with_neutral_csat as zd_neutral_csats,
        zd_tickets_with_negative_csat as zd_negative_csats,
        zd_frt_breaches,
        zd_frt_instances,
        zd_nrt_breaches,
        zd_nrt_instances,
        zd_trt_breaches,
        zd_trt_instances,
        zd_tpt_breaches,
        zd_tpt_instances,
        zd_total_business_seconds_used_to_fulfill_frt,
        zd_total_business_seconds_used_to_fulfill_nrt,
        zd_total_business_seconds_used_to_fulfill_trt,
        zd_total_business_seconds_used_to_fulfill_tpt
    from organization_zd_tickets_agg
)

select *
from final
