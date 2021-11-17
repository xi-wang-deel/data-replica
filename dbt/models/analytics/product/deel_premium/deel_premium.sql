{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["product"]
)}}

select
    c.contract_id,
    'https://admin.deel.network/contracts_new/'||c.contract_oid as admin_dash_link,
    g.contract_id as guaran_contract_id,
    c.client_profile_id,
    c.contractor_profile_id,
    c.status,
    c.contract_type,
    co.country,
    org.legal_entity_coutry_code as org_country,
    case when CAST(g.created_at as date) >= CAST(c.created_at as date) AND g.plan_notice_period is NULL then 'upgrade'
         when g.plan_notice_period is not null and g.plan_notice_period > current_date() then 'downgrade'
         when g.plan_notice_period is not null and g.plan_notice_period < current_date() then 'downgrade_over' else null end as down_or_upgrade,
    g.eligible,
    g.assessment,
    g.answers,
    case when answers[0]['contractor-agreement-reflecting-contractor-relation'] = 'Yes'
              and answers[1]['work-characteristic'] = 'None of the above'
              and answers[2]['decisions-freedom'] = 'Yes'
              and answers[3]['essential-work'] = 'No'
              then 'First 4 Questions Passed' else 'First 4 Questions Rejected' end as questionnaire_status,
    answers[0]['contractor-agreement-reflecting-contractor-relation'] as question_one_answer,
    answers[1]['work-characteristic'] as question_to_answer,
    answers[2]['decisions-freedom'] as question_three_answer,
    answers[3]['essential-work'] as question_four_answer,
    answers[4]['contractor-usage'] as question_five_answer,
    answers[5]['employee-work-comparison'] as question_six_answer,
    answers[6]['meetings'] as question_seven_answer,
    answers[7]['majority-worker-time'] as question_eight_answer,
    answers[8]['similar-work-with-company'] as question_nine_answer,
    answers[9]['similar-nature-recent-work'] as question_ten_answer,
    g.plan,
    g.plan_notice_period,
    c.created_at as contract_created_at,
    g.created_at as guaran_created_at

    from
         {{active_snapshot('contract_snapshot') }} as c
         left join {{active_snapshot('guarantees_snapshot')}} as g
                  on g.contract_id = c.contract_id
         left join {{ref('dim_contractor')}} as co
                  on c.contractor_profile_id = co.contractor_id
         left join {{active_snapshot('teams_snapshot')}} as tm
                  on c.team_id = tm.team_id
                  and tm.dbt_valid_to is null
         left join {{ref('dim_organization')}} as org
                  on tm.organization_id = org.organization_id