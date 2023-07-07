-- deel_premium.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['hourly', 'product']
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
        case when cast(g.created_at as date) >= cast(c.created_at as date) and g.plan_notice_period is null then 'upgrade'
             when g.plan_notice_period is not null and g.plan_notice_period > current_date() then 'downgrade'
             when g.plan_notice_period is not null and g.plan_notice_period < current_date() then 'downgrade_over'
        end as down_or_upgrade,
        g.eligible,
        g.assessment,
        g.answers,
        case when g.answers[0]['contractor-agreement-reflecting-contractor-relation'] = 'Yes'
                  and g.answers[1]['work-characteristic'] = 'None of the above'
                  and g.answers[2]['decisions-freedom'] = 'Yes'
                  and g.answers[3]['essential-work'] = 'No'
                then 'First 4 Questions Passed'
            else 'First 4 Questions Rejected'
        end as questionnaire_status,
        g.answers[0]['contractor-agreement-reflecting-contractor-relation'] as question_one_answer,
        g.answers[1]['work-characteristic'] as question_to_answer,
        g.answers[2]['decisions-freedom'] as question_three_answer,
        g.answers[3]['essential-work'] as question_four_answer,
        g.answers[4]['contractor-usage'] as question_five_answer,
        g.answers[5]['employee-work-comparison'] as question_six_answer,
        g.answers[6]['meetings'] as question_seven_answer,
        g.answers[7]['majority-worker-time'] as question_eight_answer,
        g.answers[8]['similar-work-with-company'] as question_nine_answer,
        g.answers[9]['similar-nature-recent-work'] as question_ten_answer,
        g.plan,
        g.plan_notice_period,
        c.created_at as contract_created_at,
        g.created_at as guaran_created_at,
        dpc.deel_premium_activated_at
    from
        {{ ref('stg_deel_public__contract') }} as c
        left join {{ ref('stg_deel_public__guarantees') }} as g
            on g.contract_id = c.contract_id
        left join {{ ref('dim_profile') }} as co
            on c.contractor_profile_id = co.profile_id
            and co.profile_type = 'contractor'
        left join {{ ref('stg_deel_public__teams') }} as tm
            on c.team_id = tm.team_id
        left join {{ ref('dim_organization') }} as org
            on tm.organization_id = org.organization_id
        left join deel_premium_created dpc
            on dpc.contract_id = c.contract_id
)

select *
from final
