--stg_simplesat__surveys.sql

{{ config(
    materialized = "view",
    schema = "simplesat",
    tags = ['simplesat']
) }}

{% set custom_field_id_list = ('26088542', '27239908', '27210181', '27169377', '26983906', '26983596', '26985619', '26986916') %}

select

    -- IDs
    id,
    question_id,
    ticket_id,
    ticket_external_id,
    survey_id,
    follow_up_answer_id,
    session,
    follow_up_answer_question_id,
    customer_id,
    ticket_collaborators_0_team_member_id,
    ticket_collaborators_0_team_member_external_id,
    ticket_team_member_id,
    ticket_team_member_external_id,

    -- Strings
    question_title,
    question_metric,
    question_type,
    sentiment,
    channel,
    customer,
    ticket_subject,
    ticket_custom_attributes_zendesk_channel,
    ip_address,
    survey_name,
    answer_label,
    reason,
    follow_up_answer_comment,
    follow_up_answer_question_title,
    follow_up_answer_question_type,
    customer_name,
    customer_email,
    customer_company_name,
    ticket_collaborators_0_team_member_name,
    ticket_collaborators_0_team_member_email,
    ticket_collaborators_0_role,
    ticket_team_member_name,
    ticket_team_member_email,
    comment,

    -- Numerics
    iff(rating = '', null, rating)::number as rating,

    -- Booleans
    iff(is_primary = '', null, is_primary)::boolean as is_primary,
    -- Dates

    -- Timestamps
    iff(created = '', null, created)::timestamp_ntz as created,
    iff(question_modified = '', null, question_modified)::timestamp_ntz as question_modified,
    iff(survey_modified = '', null, survey_modified)::timestamp_ntz as survey_modified,
    iff(modified = '', null, modified)::timestamp_ntz as modified,
    iff(follow_up_answer_modified = '', null, follow_up_answer_modified)::timestamp_ntz as follow_up_answer_modified,
    iff(follow_up_answer_question_modified = '', null, follow_up_answer_question_modified)::timestamp_ntz as follow_up_answer_question_modified,
    iff(customer_modified = '', null, customer_modified)::timestamp_ntz as customer_modified

    -- Variants

    -- Custom

from {{ ref('simplesat_raw_snapshot') }}
where
    dbt_valid_to is null
    and id not in {{ custom_field_id_list }}
