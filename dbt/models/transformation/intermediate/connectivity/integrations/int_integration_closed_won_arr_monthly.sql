-- int_integration_closed_won_arr_monthly.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with organization_to_account as (

    select
        account_id,
        organization_id
    from {{ ref('stg_salesforce_deel__accounts') }}

),

opportunities as (

    select
        account_id,
        date_trunc(
            'month',
            opportunity_won_date
        ) as closed_won_arr_forecast_month,
        closed_won_arr_forecast
    from {{ ref('int_salesforce_opportunities') }}

),

organization_onboarding as (

    select
        organization_id,
        date_trunc(
            'month',
            product_setup_basic_completed_at::timestamp_ntz
        ) as onboarded_month
    from {{ ref('int_organization_onboarding_pivoted') }}

),

org_won_arr as (

    select
        org.organization_id,
        oo.onboarded_month,
        sum(opp.closed_won_arr_forecast) as sum_closed_won_arr_forecast
    from opportunities as opp
        left join organization_to_account as org
            on opp.account_id = org.account_id
        left join organization_onboarding as oo
            on org.organization_id = oo.organization_id
    group by
        org.organization_id,
        oo.onboarded_month

),

integration_activity as (

    select
        integration_id,
        organization_id,
        activity_month,
        -- attribution window within activity month or next month
        (
            first_active_month = activity_month
            or first_active_month = dateadd(month, 1, activity_month)
        ) as was_activated_in_attribution_window
    from {{ ref('int_integration_monthly_activity') }}

),

integrations_attributable_monthly as (

    select
        activity_month,
        organization_id,
        count(integration_id) as count_attributable_integrations
    from integration_activity
    where was_activated_in_attribution_window = true
    group by
        activity_month,
        organization_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'ia.activity_month',
            'ia.organization_id', 
            'ia.integration_id'
        ]) }} as unique_key,
        ia.integration_id,
        ia.activity_month,
        ia.organization_id,
        /**
        For attributable won arr we want to say:
        - If an integration became active within the attribution window
        - Then the closed won arr is attributed to this integration as a ratio
        of how many integrations were activated in the same period
        **/
        case
            when ia.was_activated_in_attribution_window
                then coalesce(
                    div0(
                        owa.sum_closed_won_arr_forecast,
                        iam.count_attributable_integrations
                    ),
                    0
                )
            else 0
        end as enabled_closed_won_arr
    from integration_activity as ia
        left join org_won_arr as owa
            on
                ia.organization_id = owa.organization_id
                and ia.activity_month = owa.onboarded_month
        left join integrations_attributable_monthly as iam
            on
                ia.organization_id = iam.organization_id
                and ia.activity_month = iam.activity_month

)

select * from final
