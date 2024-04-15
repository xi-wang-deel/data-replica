--int_paid_marketing_conversions.sql

{{ config(
    schema = "marketing",
    materialized = "table",
    tags = ["salesforce"]
) }}

with attribution as (
    select * from {{ ref('int_attribution') }}
),

dim_country as (
    select * from {{ ref('dim_country') }}
),

aggregated as (
    select
        attribution.touched_at::date as touched_date,
        attribution.utm_medium,
        attribution.utm_source,
        lower(attribution.utm_campaign) as utm_campaign,
        case
            when
                attribution.utm_source in (
                    'facebook', 'linkedin', 'tiktok', 'quora', 'producthunt',
                    'selectsoftwarereviews', 'shortlister', 'techno-advice', 'peoplemanagingpeople', 'mvf-global'
                )
                or attribution.utm_medium in (
                    'paid-content-syndication', 'paid-lead-buy', 'sponsored-newsletter', 'sponsored-post', 'podcast'
                )
                then lower(attribution.utm_content)
        end as utm_content,
        case
            when
                attribution.utm_source in (
                    'linkedin', 'quora', 'twitter', 'peoplemanagingpeople', 'tiktok', 'mvf-global',
                    'producthunt', 'recruiterslineup', 'selectsoftwarereviews', 'shortlister', 'techno-advice'
                )
                or attribution.utm_medium in (
                    'paid-content-syndication', 'paid-lead-buy', 'sponsored-newsletter', 'sponsored-post'
                )
                then null
            else dim_country.alpha_2
        end as iso_country_code_2,
        count(attribution.touchpoint_id) as num_touchpoints,
        sum(attribution.prospect_multiplier) as num_prospects,
        sum(attribution.prospect_multiplier * attribution.marketing_qualified) as num_marketing_qualified,
        sum(attribution.prospect_multiplier * attribution.sales_ready) as num_sales_ready,
        sum(attribution.prospect_multiplier * attribution.demo_occurred) as num_demo_occurred,
        sum(attribution.prospect_multiplier * attribution.sales_working) as num_sales_working,
        sum(attribution.downloads) as num_downloads,

        sum(attribution.opportunity_multiplier) as num_opportinities,
        sum(attribution.opportunity_multiplier * attribution.sales_qualified) as num_sales_qualified,
        sum(attribution.opportunity_multiplier * attribution.closed_won) as num_closed_won,
        sum(attribution.opportunity_multiplier * attribution.pipeline_arr_generated) as pipeline_arr_generated,
        sum(attribution.opportunity_multiplier * attribution.pipeline_arr_open) as pipeline_arr_open,
        sum(
            attribution.opportunity_multiplier
            * attribution.closed_won_arr_forecast
        ) as closed_won_arr_forecast,
        sum(attribution.opportunity_multiplier * attribution.realized_revenue) as realized_revenue,
        sum(attribution.opportunity_multiplier * attribution.estimated_sqo_arr_forecast) as estimated_sqo_arr_forecast
    from
        attribution
        left join dim_country
            on attribution.prospect_country_name = dim_country.name
    where
        attribution.utm_medium in (
            'article', 'ctv', 'display', 'native-ads', 'paid-company-listing', 'paid-content-syndication', 'paid-listicle',
            'paid-lead-buy', 'paid-search', 'paid-social', 'paid-video', 'podcast', 'print-ad', 'sponsored-newsletter',
            'sponsored-post'
        )
    {{ dbt_utils.group_by(n=6) }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['touched_date',
                                    'utm_source',
                                    'utm_medium',
                                    'utm_campaign',
                                    'utm_content',
                                    'iso_country_code_2'
                                    ]
                                    ) }} as date_campaign_country_id,
        *
    from aggregated
)

select * from final
