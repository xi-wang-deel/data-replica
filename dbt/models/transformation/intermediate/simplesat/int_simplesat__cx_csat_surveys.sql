{{ config(
    materialized = "table",
    schema = "simplesat",
    tags = ["simplesat"]
) }}
--- This is for Customer Support CSATs Survey - has multiple questions per Survey consolidated here
with cte as (
    select
        nullif(ticket_external_id::varchar, '') as ticket_external_id,
        nullif(rating::varchar, '') as rating,
        follow_up_answer_comment,
        answer_label,
        question_id,
        comment,
        ticket_team_member_email
    from {{ ref('stg_simplesat__simplesat') }}
    where nullif(survey_id, '') = '21295'-- and dbt_valid_to is null
)

select
    a.ticket_external_id as external_id,
    a.ticket_team_member_email as ticket_team_member_email,
    a.rating as agent_csat_score,
    a.follow_up_answer_comment as follow_up_answer,
    case when b.rating = 4 then 'Yes' else 'No' end as agent_resolution,
    c.rating as agent_empathy_score,
    d.rating as deel_csat,
    e.answer_label as agent_csat_reason,
    f.comment as other_feedback
from cte as a
    left join cte as b on a.ticket_external_id = b.ticket_external_id and b.question_id = 63682
    left join cte as c on a.ticket_external_id = c.ticket_external_id and c.question_id = 63681
    left join cte as d on a.ticket_external_id = d.ticket_external_id and d.question_id = 63680
    left join cte as e on a.ticket_external_id = e.ticket_external_id and e.question_id = 63679
    left join cte as f on a.ticket_external_id = f.ticket_external_id and f.question_id = 63678

where a.question_id = 63683
--and other_feedback is not null
order by 1 desc
