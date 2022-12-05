-- base_legalpad_salesforce_time_tracking.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with
    stg_salesforce_user as (select * from {{ ref("stg_legalpad_salesforce__user") }}
    ),

    stg_salesforce_timeentry as (select * from {{ ref("stg_legalpad_salesforce__timeentry") }}
    ),

    transformed_ttt_table as (
        select
            stg_salesforce_timeentry.time_entry_id,
            stg_salesforce_timeentry.name as ttt_name,
            stg_salesforce_timeentry.task_date_c as ttt_date,
            concat(
                stg_salesforce_user.first_name, ' ', stg_salesforce_user.last_name
            ) as ttt_owner_name,
            stg_salesforce_timeentry.hours_c as hours,
            stg_salesforce_timeentry.details_c as ttt_details,
            case
                when stg_salesforce_timeentry.task_type_c = 'Intake Support'
                then 'Intake Support and Review'
                when stg_salesforce_timeentry.task_type_c = 'Intake Review'
                then 'Intake Support and Review'
                when
                    stg_salesforce_timeentry.task_type_c
                    = 'Scheduling Case-Related Meetings'
                then 'Client Communication'
                when stg_salesforce_timeentry.task_type_c = 'Meetings - Client Call'
                then 'Client Communication'
                when
                    stg_salesforce_timeentry.task_type_c
                    = 'Post-Submission Client Communication'
                then 'Client Communication'
                when stg_salesforce_timeentry.task_type_c = 'Client Questions'
                then 'Client Communication'
                when
                    stg_salesforce_timeentry.task_type_c = 'Client Prompting/Reminders'
                then 'Client Communication'
                when
                    stg_salesforce_timeentry.task_type_c
                    = 'Client Communications - Other'
                then 'Client Communication'
                when
                    stg_salesforce_timeentry.task_type_c
                    = 'Communications - Internal - Case-Related Call'
                then 'Internal Case Communication and Management'
                when
                    stg_salesforce_timeentry.task_type_c
                    = 'Pipeline Review/Salesforce Updates'
                then 'Internal Case Communication and Management'
                when stg_salesforce_timeentry.task_type_c = 'Screenshotting'
                then 'Other'
                when stg_salesforce_timeentry.task_type_c = 'Job Offer Letter'
                then 'Other'
                when stg_salesforce_timeentry.task_type_c = 'Exhibit List'
                then 'Other'
                when stg_salesforce_timeentry.task_type_c = 'Cover Letter'
                then 'Other'
                when stg_salesforce_timeentry.task_type_c = 'LCA'
                then 'Other'
                when
                    stg_salesforce_timeentry.task_type_c
                    = 'Academic Evaluation Requests/Translation Requests'
                then 'Other'
                when stg_salesforce_timeentry.task_type_c = 'Client Communication'
                then 'Client Communication'
                when stg_salesforce_timeentry.task_type_c = 'Client Onboarding'
                then 'Client Onboarding'
                when stg_salesforce_timeentry.task_type_c = 'Pre-Call Case Planning'
                then 'Pre-Call Case Planning'
                when stg_salesforce_timeentry.task_type_c = 'Post-Call Case Strategy'
                then 'Post-Call Case Strategy'
                when stg_salesforce_timeentry.task_type_c = 'Expert Testimonials'
                then 'Expert Testimonials'
                when stg_salesforce_timeentry.task_type_c = 'Petition Compiling'
                then 'Petition Compiling'
                when stg_salesforce_timeentry.task_type_c = 'Immigration Forms'
                then 'Immigration Forms'
                when stg_salesforce_timeentry.task_type_c = 'Support Letters'
                then 'Support Letters'
                when stg_salesforce_timeentry.task_type_c = 'Final Petition Prep'
                then 'Final Petition Prep'
                when
                    stg_salesforce_timeentry.task_type_c
                    = 'RFE/RFE Response - General Work'
                then 'RFE/RFE Response - General Work'
                when
                    stg_salesforce_timeentry.task_type_c
                    = 'Denial/Resubmission - General Work'
                then 'Denial/Resubmission - General Work'
                when stg_salesforce_timeentry.task_type_c = 'Internal Admin & Other'
                then 'Internal Admin & Other'
                when stg_salesforce_timeentry.task_type_c = 'Other'
                then 'Other'
                when stg_salesforce_timeentry.task_type_c = 'Time Entry Review'
                then 'Time Entry Review'
                when stg_salesforce_timeentry.task_type_c = 'IA-Case Strategy Planning'
                then 'IA-Case Strategy Planning'
                when stg_salesforce_timeentry.task_type_c = 'IA-Client Onboarding'
                then 'IA-Client Onboarding'
                when stg_salesforce_timeentry.task_type_c = 'IA-Denial General Work'
                then 'IA-Denial General Work'
                when stg_salesforce_timeentry.task_type_c = 'IA-Final Petition Review'
                then 'IA-Final Petition Review'
                when stg_salesforce_timeentry.task_type_c = 'IA-Internal Admin & Other'
                then 'IA-Internal Admin & Other'
                when stg_salesforce_timeentry.task_type_c = 'IA-Letter Edits'
                then 'IA-Letter Edits'
                when stg_salesforce_timeentry.task_type_c = 'IA-Meetings - Client Call'
                then 'IA-Meetings - Client Call'
                when
                    stg_salesforce_timeentry.task_type_c = 'IA-Questions - Immigration'
                then 'IA-Questions - Immigration'
                when stg_salesforce_timeentry.task_type_c = 'IA-Questions - Intakes'
                then 'IA-Questions - Intakes'
                when stg_salesforce_timeentry.task_type_c = 'IA-RFE General Work'
                then 'IA-RFE General Work'
                when stg_salesforce_timeentry.task_type_c = 'IA-Sales Call'
                then 'IA-Sales Call'
                when stg_salesforce_timeentry.task_type_c = 'IA-Time Entry Review'
                then 'IA-Time Entry Review'
            end as ttt_type_clean,
            stg_salesforce_timeentry.stage_name_c as case_stage,
            stg_salesforce_timeentry.case_id_c as case_id
        from stg_salesforce_timeentry
        left join
            stg_salesforce_user
            on stg_salesforce_user.user_id = stg_salesforce_timeentry.owner_id
        order by stg_salesforce_timeentry.case_id_c, task_date_c asc
    )

select *
from transformed_ttt_table