--weekly_onboarding_and_activation_metrics.sql
{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "onboarding",
    tags = ["hourly", "product"]
) }}

with recursive date_spine as (
    -- start from '2022-07-01'
    select date_trunc(week, '2022-07-01'::date) as spine_week
    union all
    select dateadd(week, 1, spine_week)
    from date_spine
    -- continue until the current date
    where spine_week < date_trunc(week, current_date)
),

signed_up as (
    select
        date_trunc(week, created_at)::date as date,
        profile_type,
        'no tier' as tier,
        count(distinct case when created_at is not null then profile_id end) as count_signed_up
    from {{ ref('int_signup_and_onboarding_pivoted') }}
    group by all

    union all

    select
        date_trunc(week, fo.organization_created_at) as date,
        fo.profile_type,
        coalesce(bo.cs_customer_tier, 'no tier') as tier,
        count(distinct case when fo.organization_created_at is not null then fo.organization_id end) as count_signed_up
    from {{ ref('int_organization_onboarding_pivoted') }} as fo
        left join {{ ref('base_organization') }} as bo
            on fo.organization_id = bo.organization_id
    group by all
),

signup_completed as (
    select
        date_trunc(week, profile_completed)::date as date,
        profile_type,
        'no tier' as tier,
        count(distinct case when profile_completed is not null then profile_id end) as count_signup_completed
    from {{ ref('int_signup_and_onboarding_pivoted') }}
    group by all

    union all

    select
        date_trunc(week, fo.first_profile_completed_step_at) as date,
        fo.profile_type,
        coalesce(bo.cs_customer_tier, 'no tier') as tier,
        count(distinct case when fo.first_profile_completed_step_at is not null then fo.organization_id end) as count_signup_completed
    from {{ ref('int_organization_onboarding_pivoted') }} as fo
        left join {{ ref('base_organization') }} as bo
            on fo.organization_id = bo.organization_id
    group by all
),

onboarded as (
    select
        date_trunc(week, onboarding_completed)::date as date,
        profile_type,
        'no tier' as tier,
        count(distinct case when onboarding_completed is not null then profile_id end) as count_onboarded
    from {{ ref('int_signup_and_onboarding_pivoted') }}
    group by all

    union all

    select
        date_trunc(week, fo.product_setup_basic_completed_at) as date,
        fo.profile_type,
        coalesce(bo.cs_customer_tier, 'no tier') as tier,
        count(distinct case when fo.product_setup_basic_completed_at is not null then fo.organization_id end) as count_onboarded_orgs
    from {{ ref('int_organization_onboarding_pivoted') }} as fo
        left join {{ ref('base_organization') }} as bo
            on fo.organization_id = bo.organization_id
    group by all
),

activated as (
    select
        date_trunc(week, first_invoice_paid_at)::date as date,
        type as profile_type,
        'no tier' as tier,
        count(profile_id) as count_activated
    from {{ ref('int_signup_and_onboarding_invoices') }}
    group by all

    union all

    select
        date_trunc(week, fo.first_paid_invoice_at) as date,
        fo.profile_type,
        coalesce(bo.cs_customer_tier, 'no tier') as tier,
        count(distinct case when fo.first_paid_invoice_at is not null then fo.organization_id end) as count_activated_orgs
    from {{ ref('int_organization_onboarding_pivoted') }} as fo
        left join {{ ref('base_organization') }} as bo
            on fo.organization_id = bo.organization_id
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_spine.spine_week', 'signed_up.profile_type', 'signed_up.tier']) }} as unique_key,
        date_spine.spine_week,
        signed_up.profile_type,
        signed_up.tier,
        signed_up.count_signed_up,
        signup_completed.count_signup_completed,
        onboarded.count_onboarded,
        activated.count_activated
    from date_spine
        left join signed_up
            on date_spine.spine_week = signed_up.date
        left join signup_completed
            on
                signed_up.date = signup_completed.date
                and signed_up.profile_type = signup_completed.profile_type
                and signed_up.tier = signup_completed.tier
        left join onboarded
            on
                signed_up.date = onboarded.date
                and signed_up.profile_type = onboarded.profile_type
                and signed_up.tier = onboarded.tier
        left join activated
            on
                signed_up.date = activated.date
                and signed_up.profile_type = activated.profile_type
                and signed_up.tier = activated.tier
    where date_spine.spine_week is not null
)

select * from final
