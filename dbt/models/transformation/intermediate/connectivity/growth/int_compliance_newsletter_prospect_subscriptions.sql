-- int_compliance_newsletter_prospect_subscriptions

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with prospects as (

    select *
    from {{ ref('stg_deel_public__compliance_digest_newsletter_users') }}
    where is_email_verified = true

),

countries_per_user as (

    select
        subs_countries.compliance_newsletter_user_id,
        lower(array_to_string(
            array_agg(distinct countries.name) within group (order by countries.name),
            ', '
        )) as countries
    from {{ ref('stg_deel_public__compliance_digest_newsletter_subscriptions') }} as subs_countries
        inner join {{ ref('stg_seeds_countries') }} as countries
            on subs_countries.country_code = countries.alpha_2
    group by 1

),

final as (

    select
        prospects.compliance_newsletter_user_id,
        prospects.compliance_newsletter_user_uuid,

        prospects.user_email,
        prospects.frequency,
        prospects.subscription_source,
        prospects.compliance_categories,
        countries_per_user.countries,

        true as is_subscribed,

        prospects.email_verified_at,
        prospects.created_at,
        prospects.updated_at

    from prospects
        left join countries_per_user
            on prospects.compliance_newsletter_user_id = countries_per_user.compliance_newsletter_user_id

)

select *
from final
