-- deel_premium.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly', 'product'],
    enabled = false
) }}

with deel_premium_created as (
    select
        contract_id,
        created_at as deel_premium_activated_at
    from {{ ref('stg_deel_public__service_reports') }}
    where type = 'deel_guarantee'
    qualify row_number() over (partition by contract_id order by deel_premium_activated_at asc) = 1
),

-- Logic for created and activated Deel Premium from Egor Yatsuk - DEV Lead
-- when Premium is activated by client and contract is signed both sides ServiceReport with type = 'deel_guarantee' is created, createdAt timestamp is the moment when plan is populated in Guarantee table.
-- Service report can be created for the future period, if the contract effective date is in the next month for example. periodId field identifies when Premium actually starts working, it happens the same date as contract effective date.
-- So if we need to find when contract got upgraded to Premium - it’s ServiceReport createdAt timestamp.
-- If we want to know when Premium starts working - it’s not earlier than contract effective date and not later than ServiceReport periodId

final as (
    select
        c.contract_id,
        'https://admin.deel.network/contracts_new/' || c.contract_oid as admin_dash_link,
        g.contract_id as guaran_contract_id,
        c.client_profile_id,
        c.contractor_profile_id,
        c.status,
        c.contract_type,
        co.country,
        org.legal_entity_country_code as org_country,
        case
            when
                cast(g.created_at as date) = cast(c.created_at as date)
                and g.created_at > c.created_at then 'purchased_with_premium'
            when
                cast(g.created_at as date) >= cast(c.created_at as date)
                and g.plan_notice_period is null then 'upgrade'
            when
                g.plan_notice_period is not null
                and g.plan_notice_period > current_date() then 'downgrade'
            when
                g.plan_notice_period is not null
                and g.plan_notice_period < current_date() then 'downgrade_over'
        end as down_or_upgrade,
        g.eligible,
        g.assessment,
        g.questionnaire_status,
        g.question_one_answer,
        g.question_to_answer,
        g.question_three_answer,
        g.question_four_answer,
        g.question_five_answer,
        g.question_six_answer,
        g.question_seven_answer,
        g.question_eight_answer,
        g.question_nine_answer,
        g.question_ten_answer,
        g.plan,
        g.plan_notice_period,
        c.created_at as contract_created_at,
        g.created_at as guaran_created_at,
        dpc.deel_premium_activated_at
    from
        {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__guarantees') }} as g
            on c.contract_id = g.contract_id
        left join {{ ref('dim_profile') }} as co
            on
                c.contractor_profile_id = co.profile_id
                and co.profile_type = 'contractor'
        left join {{ ref('stg_deel_public__teams') }} as tm
            on c.team_id = tm.team_id
        left join {{ ref('dim_organization') }} as org
            on tm.organization_id = org.organization_id
        left join deel_premium_created as dpc
            on c.contract_id = dpc.contract_id
)

select *
from final
