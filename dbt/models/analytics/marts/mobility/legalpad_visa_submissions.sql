-- legalpad_visa_submissions.sql

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'submission_id',
    tags = ['legalpad']
  )
}}

with subs_and_cases as (
    select
        submissions.submission_id,
        submissions.sub_name,
        submissions.sub_date,
        submissions.created_date,
        submissions.sub_type,
        submissions.sub_result,
        submissions.sub_result_date,
        submissions.is_approved,
        cases.sf_case_id,
        cases.case_status,
        cases.case_subject,
        cases.case_type,
        cases.case_create_date,
        cases.case_production_start_date,
        cases.case_production_end_date,
        cases.case_approval_date,
        cases.case_closed_date,
        cases.opportunity_id
    from
        {{ ref("int_salesforce_legalpad_submissions") }} as submissions
        left join {{ ref("int_salesforce_legalpad_cases") }} as cases
            on cases.sf_case_id = submissions.case_id
)

select *
from subs_and_cases
where subs_and_cases.sub_type not in ('Withdraw Request')
order by subs_and_cases.sub_name asc