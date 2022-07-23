{{ config(
    materialized = "table",
    schema = "simplesat",
    tags = ["simplesat"]
) }}

select 
    a.ticket_external_id as external_id,
    a.rating as agent_csat_score,
    a.follow_up_answer_comment as follow_up_answer,
    b.rating as agent_resolution,
    c.rating as agent_empathy_score,
    d.rating as deel_csat,
    e.answer_label as agent_csta_reason,
    f.answer_label as other_feedback
from {{ source('api','simplesat_api_data') }} a
    left join {{ source('api','simplesat_api_data') }} b on b.ticket_external_id = a.ticket_external_id and b.question_id = 63682
    left join {{ source('api','simplesat_api_data') }} c on c.ticket_external_id = a.ticket_external_id and c.question_id = 63681
    left join {{ source('api','simplesat_api_data') }} d on d.ticket_external_id = a.ticket_external_id and d.question_id = 63680
    left join {{ source('api','simplesat_api_data') }} e on e.ticket_external_id = a.ticket_external_id and e.question_id = 63679
    left join {{ source('api','simplesat_api_data') }} f on f.ticket_external_id = a.ticket_external_id and f.question_id = 63678


where a.survey_id = 21295
    and a.question_id = 63683
    and other_feedback is not null
order by 1 desc