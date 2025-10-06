-- int_braze_outbound_users

{{
  config(
    materialized = 'table',
    schema       = 'marketing',
    tags         = ['bi_daily']
  )
}}

with unsubscribe_info as (
    select distinct email
    from {{ ref('unsubscribe_list') }}
),

profiles as (
    select
        i.user_id,
        i.email,
        i.first_name,
        i.last_name,
        i.profile_id,
        i.profile_type,
        i.is_employee,
        i.country as profile_country,
        i.is_eligible_for_advance,
        i.kyc,
        i.tax_residence_country,
        iff(ui.email is not null, true, false) as is_unsubscribed
    from
        {{ ref('int_profile') }} as i
        left join unsubscribe_info as ui
            on i.email = ui.email
    where
        not is_unsubscribed
        and i.email not like ('%service.account%')
),

roles as (
    select
        profile_id,
        organization_id,
        role,
        job_title
    from {{ ref('stg_deel_public__organization_profiles') }}
),

enriched_fields as (
    select
        deel_client_profile_id,
        account_user_email,
        department_enriched,
        hire_date_enriched,
        job_title_enriched,
        linkedin_profile_url_enriched,
        country_enriched,
        city_enriched,
        direct_phone_number_enriched,
        management_level_enriched
    from {{ ref('int_account_user_enriched') }}
    qualify row_number() over (
        partition by deel_client_profile_id
        order by account_user_created_at asc
    ) = 1
),

account_users as (
    select
        account_user_id,
        contact_id,
        account_user_email
    from {{ ref('int_account_users') }}
),

marketing_qualified as (
    select
        account_user_id,
        marketing_qualified_at::date as marketing_qualified_at
    from {{ ref('int_account_user_marketing_qualification') }}
),

open_opp as (
    select distinct opportunity_main_contact_id
    from
        {{ ref('int_salesforce_opportunities') }}
    where
        lower(stage_name) not in ('unqualified', 'closed lost', 'closed won', 'onboarding', 'pre-qualification')
),

stages as (
    select
        au.account_user_email,
        max(mq.marketing_qualified_at) as marketing_qualified_at,
        max(coalesce(oo.opportunity_main_contact_id, false)) as has_open_opportunity
    from
        account_users as au
        left join marketing_qualified as mq
            on au.account_user_id = mq.account_user_id

        left join open_opp as oo
            on au.contact_id = oo.opportunity_main_contact_id
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'p.user_id',
            'p.profile_id',
            'r.organization_id'
        ]) }} as user_profile_org_key,
        p.*,
        r.organization_id,
        r.role,
        r.job_title,
        e.department_enriched,
        e.hire_date_enriched,
        e.job_title_enriched,
        e.linkedin_profile_url_enriched,
        e.country_enriched,
        e.city_enriched,
        e.direct_phone_number_enriched,
        e.management_level_enriched,
        stg.marketing_qualified_at,
        stg.has_open_opportunity

    from profiles as p

        left join roles as r
            on p.profile_id = r.profile_id

        left join enriched_fields as e
            on p.email = e.account_user_email

        left join stages as stg
            on p.email = stg.account_user_email

)

select * from final
