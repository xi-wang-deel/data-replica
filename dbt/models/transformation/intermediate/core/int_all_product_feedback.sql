-- int_all_product_feedback.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['hourly'],
) }}

with csat as (
    select
        created_at,
        review_id::varchar as review_id,
        message,
        case
            when team_name = 'Documents' or product = 'compliance documents and verification' then 'Documents'
            when team_name in ('mobility', 'Immigration') then 'Immigration'
            else team_name
        end as team,
        'CSAT' as type
    from {{ ref('stg_deel_public__product_reviews') }}
    where
        rating in ('bad', 'neutral')
        and
        message is not null
),

l1 as (
    select
        ti.created_at,
        ti.ticket_id::varchar as review_id,
        case
            when startswith(ti.description, 'Conversation') then ca.requester_comments_list
            when startswith(ti.description, '**IMPORTANT**_:')
                then
                    iff(
                        substring(
                            ti.description,
                            position('💚' in ti.description) + length('💚'),
                            position('💙' in ti.description) - (position('💚' in ti.description) + length('💚'))
                        )
                        = '',
                        ca.requester_comments_list,
                        substring(
                            ti.description,
                            position('💚' in ti.description) + length('💚'),
                            position('💙' in ti.description) - (position('💚' in ti.description) + length('💚'))
                        )
                    )
            else ti.description
        end as message,
        case
            when ti.zd_rc_0_product_team = 'Mobility' then 'Immigration'
            else ti.zd_rc_0_product_team
        end as team,
        'L1' as type
    from
        {{ ref('int_zendesk_support_deel__tickets') }} as ti
        left join {{ ref('stg_zendesk_support_deel__groups') }} as gr
            on ti.group_id = gr.group_id
        left join {{ ref('int_zendesk_support_deel__ticket_comments_aggregated') }} as ca
            on ti.ticket_id = ca.ticket_id
    where
        gr.group_category = 'L1 Support'
),

l2 as (
    select
        created_at,
        issue_key::varchar as review_id,
        issue_description as message,
        case
            when issue_type = 'TechOps - Mobility' then 'Immigration'
            when issue_type = 'TechOps - Onboarding' then 'Onboarding'
            when issue_type = 'TechOps - Documents' then 'Documents'
            else issue_type
        end as team,
        'L2' as type
    from {{ ref('int_jira_deel__issues') }}
    where
        project_key = 'OSHD'
        and
        issue_description is not null
),

l3 as (
    select
        created_at,
        issue_key::varchar as review_id,
        issue_description as message,
        case
            when sop_team = 'Mobility' then 'Immigration'
            else sop_team
        end as team,
        'L3' as type
    from {{ ref('int_jira_deel__issues') }}
    where
        project_key = 'ENGESC'
        and
        issue_description is not null
),

ai as (
    select
        message_created_at as created_at,
        conversation_pk_id::varchar as review_id,
        question as message,
        case
            when
                (
                    contains(lower(question), 'mobility')
                    or contains(lower(question), 'immigration')
                    or contains(lower(question), 'visa')
                )
                and
                (
                    contains(lower(items_in_interest), 'mobility')
                    or contains(lower(items_in_interest), 'visa')
                    or contains(lower(items_in_interest), 'document')
                    or contains(lower(items_in_interest), 'visa')
                    or contains(lower(items_in_interest), 'immigration')
                    or contains(lower(items_in_interest), 'permit')
                    or contains(lower(items_in_interest), 'verification letter')
                )
                then 'Immigration'
            when contains(lower(question), 'documents') then 'Documents'
            when
                contains(lower(question), 'onboarding')
                and contains(lower(items_in_interest), 'onboarding')
                then 'Onboarding'
            else 'Unknown'
        end as team,
        'AI' as type
    from {{ ref('int_deel_ai_conversation_messages') }}
    where message_type = 'ai'
),

feedback as (
    select
        created_at,
        issue_key::varchar as review_id,
        issue_description as message,
        case
            when pf_product_team in ('Mobility', 'Immigration') then 'Immigration'
            when pf_product_team in ('Onboarding', 'On & Offboarding') then 'Onboarding'
            else pf_product_team
        end as team,
        'Product Feedback' as type
    from
        {{ ref('int_jira_deel__issues') }}
    where
        project_key = 'PF'
        and
        issue_description is not null
),

f_union as (

    select *
    from csat

    union all

    select *
    from l1

    union all

    select *
    from l2

    union all

    select *
    from l3

    union all

    select *
    from ai

    union all

    select *
    from feedback

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['review_id', 'type']) }} as unique_key,
        created_at,
        review_id,
        message,
        team,
        type
    from
        f_union
)

select *
from final
