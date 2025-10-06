
{% snapshot simplesat_raw_snapshot %}

{{ config(
    tags = ['simplesat', 'simplesat_snapshot'],
    target_schema = 'DBT_simplesat',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}


select 
    id,
    created,
    question_id,
    question_modified,
    question_title,
    question_metric,
    question_type,
    sentiment,
    channel,
    customer,
    ticket_id,
    ticket_external_id,
    ticket_subject,
    ticket_custom_attributes_zendesk_channel,
    ip_address,
    is_primary,
    rating,
    survey_id,
    survey_modified,
    survey_name,
    session,
    answer_label,
    modified,
    reason,
    follow_up_answer_id,
    follow_up_answer_modified,
    follow_up_answer_comment,
    follow_up_answer_question_id,
    follow_up_answer_question_modified,
    follow_up_answer_question_title,
    follow_up_answer_question_type,
    customer_id,
    customer_modified,
    customer_name,
    customer_email,
    customer_company_name,
    ticket_collaborators_0_role,
    ticket_collaborators_0_team_member_id,
    ticket_collaborators_0_team_member_name,
    ticket_collaborators_0_team_member_email,
    ticket_collaborators_0_team_member_external_id,
    ticket_team_member_id,
    ticket_team_member_name,
    ticket_team_member_email,
    ticket_team_member_external_id,
    comment
from 
    {{ source('api','simplesat_api_data') }}

{% endsnapshot %}