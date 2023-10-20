{{ config(
    materialized = "table",
    schema = "simplesat",
    tags = ["simplesat"]
) }}
--- This is for HRX CSATs Survey - only has one question per Survey
select
    id as simplesat_id,  -- in the future we will probably have multiple entries per ticket, so we will need this
    survey_name,
    survey_id,
    iff(length(ticket_external_id) > 20, null, ticket_external_id) as external_id,
    created as survey_created_at,
    rating as agent_csat_score,
    follow_up_answer_comment as follow_up_answer,
    customer_name,
    customer_email,
    customer_company_name,
    ticket_team_member_email,
    ticket_team_member_name

from {{ ref('simplesat_raw_snapshot') }}
where
    survey_id in ('48292', '87991') --survey_name = 'L2 Support Survey' for ZD & 'HRX NPS Survey' for EOR model only
    and dbt_valid_to is null
