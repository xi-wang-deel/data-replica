-- base_salesforce_submissions.sql
{{ config(materialized="view") }}

with
    stg_salesforce_user as (
        select
            stg_salesforce_user.id as u_id, stg_salesforce_user.name as sub_owner_name
        from {{ ref("stg_salesforce_user") }}
    ),
    stg_salesforce_submission as (
        select
            stg_salesforce_submission.id,
            stg_salesforce_submission.case__c as case_id,
            stg_salesforce_submission.case_subject__c as case_subject,
            stg_salesforce_submission.name as sub_name,
            stg_salesforce_submission.submission_date__c as sub_date,
            stg_salesforce_submission.createddate,
            stg_salesforce_submission.submission_type__c as sub_type,
            stg_salesforce_submission.result__c as sub_result,
            stg_salesforce_submission.result_date__c as sub_result_date,
            stg_salesforce_submission.binary_approval__c as binary_approval_marker,
            stg_salesforce_submission.submission_owner__c as sub_owner_id
        from {{ ref("stg_salesforce_submission") }}
        where stg_salesforce_submission.isdeleted = false
    ),
    join_all_objects as (
        select *
        from stg_salesforce_submission
        left join
            stg_salesforce_user
            on stg_salesforce_user.u_id = stg_salesforce_submission.sub_owner_id
    )
select *
from join_all_objects