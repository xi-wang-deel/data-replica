-- base_salesforce_cases.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with
    stg_salesforce_case as (select * from {{ ref("stg_legalpad_salesforce__case") }}),
    stg_salesforce_user_owner as (
        select
            stg_salesforce_user.user_id as u_id,
            stg_salesforce_user.name as case_owner,
            stg_salesforce_user.is_imm_spec
        from {{ ref("stg_legalpad_salesforce__user") }}
    ),
    stg_salesforce_user_ea as (
        select
            stg_salesforce_user.user_id as u_ea_id,
            stg_salesforce_user.name as engaged_attorney_name
        from {{ ref("stg_legalpad_salesforce__user") }}
    ),
    stg_salesforce_user_ism as (
        select
            stg_salesforce_user.user_id as u_ism_id,
            stg_salesforce_user.name as ism_name
        from {{ ref("stg_legalpad_salesforce__user") }}
    ),
    stg_salesforce_recordtype as (
        select
            stg_salesforce_recordtype.record_type_id as rt_id,
            stg_salesforce_recordtype.name as record_type
        from {{ ref("stg_legalpad_salesforce__recordtype") }}
    ),
    stg_salesforce_contact_ben as (
        select
            stg_salesforce_contact.id as c_id,
            stg_salesforce_contact.name as beneficiary_name,
            stg_salesforce_contact.firstname,
            stg_salesforce_contact.lastname,
            stg_salesforce_contact.email as beneficiary_email,
            stg_salesforce_contact.phone
        from {{ ref("stg_legalpad_salesforce__contact") }}
    ),
    stg_salesforce_contact_company_contact as (
        select
            stg_salesforce_contact.id as cc_id,
            stg_salesforce_contact.name as company_contact_name,
            stg_salesforce_contact.firstname as company_contact_firstname,
            stg_salesforce_contact.lastname as company_contact_lastname
        from {{ ref("stg_legalpad_salesforce__contact") }}
    ),
    stg_salesforce_contact_els as (
        select
            stg_salesforce_contact.id as c_els_id,
            stg_salesforce_contact.name as els_name,
            stg_salesforce_contact.firstname as els_firstname,
            stg_salesforce_contact.lastname as els_lastname,
            stg_salesforce_contact.email as els_email
        from {{ ref("stg_legalpad_salesforce__contact") }}
    ),
    stg_salesforce_account as (
        select
            stg_salesforce_account.account_id,
            stg_salesforce_account.account_name
        from {{ ref("stg_legalpad_salesforce__account") }}
    ),
    join_all_objects as (
        select
            *,

            -- strings
            case
                when
                    stg_salesforce_case.stage__c in (
                        'Awaiting Assignment',
                        'Intakes',
                        'Intakes Sent',
                        'Intakes Received',
                        'Intakes Review',
                        'Case Strategy',
                        'Drafting + Client Review',
                        'RFE Received + Scheduling Call',
                        'RFE Strategy',
                        'Awaiting RFE Docs/Info',
                        'RFE Response Prep',
                        'RFE Response Shipping',
                        'Denial Received',
                        'Shipping'
                    )
                    and stg_salesforce_case.status in ('Open', 'Pending Assignment')
                then true
                else false
            end as active_case,

            case
                when
                    stg_salesforce_case.stage__c in ('Awaiting Assignment', 'Intakes')
                    and stg_salesforce_case.status in ('Open', 'Pending Assignment')
                then true
                else false
            end as intakes_case,

            -- Dates
            date(stg_salesforce_case.closeddate)
            - date(stg_salesforce_case.createddate) as case_age_days

        from stg_salesforce_case
        left join
            stg_salesforce_recordtype
            on stg_salesforce_recordtype.rt_id = stg_salesforce_case.recordtypeid
        left join
            stg_salesforce_user_owner
            on stg_salesforce_user_owner.u_id = stg_salesforce_case.ownerid
        left join
            stg_salesforce_user_ea
            on stg_salesforce_user_ea.u_ea_id = stg_salesforce_case.engaged_attorney__c
        left join
            stg_salesforce_user_ism
            on stg_salesforce_user_ism.u_ism_id = stg_salesforce_case.ism__c
        left join
            stg_salesforce_contact_ben
            on stg_salesforce_contact_ben.c_id
            = stg_salesforce_case.beneficiary_applicant_id__c
        left join
            stg_salesforce_contact_company_contact
            on stg_salesforce_contact_company_contact.cc_id
            = stg_salesforce_case.contactid
        left join
            stg_salesforce_contact_els
            on stg_salesforce_contact_els.c_els_id
            = stg_salesforce_case.engagement_letter_signatory_case__c
        left join
            stg_salesforce_account
            on stg_salesforce_account.account_id = stg_salesforce_case.accountid
    ),
    column_renaming as (
        select
            id as case_id,
            coalesce(petition_token__c, app2_id__c) as case_product_id,
            casenumber,
            case_record_subtype__c as case_type,
            status as case_status,
            stage__c as case_stage,
            substage_display__c as case_substage,
            subject as case_subject,
            u_id as case_owner_id,
            case_owner,
            case_owner_department__c as case_owner_department,
            is_imm_spec as is_owned_by_immigration_specialist,
            ism__c as ism_id,
            ism_name,
            engaged_attorney__c as engaged_attorney_id,
            engaged_attorney_name,
            c_id as beneficiary_id,
            beneficiary_name,
            firstname as beneficiary_firstname,
            lastname as beneficiary_lastname,
            beneficiary_email,
            beneficiary_profile__c as beneficiary_type,
            account_name as company_name,
            contactid as company_contact_id,
            company_contact_name,
            company_contact_firstname,
            company_contact_lastname,
            contactemail as company_contact_email,
            contactphone as company_contact_phone,
            engagement_letter_signatory_case__c as case_els_id,
            els_name,
            els_firstname,
            els_lastname,
            els_email,
            createddate as case_create_date,
            finance_handoff_date__c as case_handoff_to_finance_date,
            production_start_date__c as case_production_start_date,
            production_end_date__c as case_production_end_date,
            approval_date__c as case_approval_date,
            closeddate as case_closed_date,
            last_action__c as case_last_action,
            last_action_date__c as case_last_action_date,
            points_earned__c as case_incentive_points_earned,
            petition_token__c as app1_id,
            app2_id__c as app2_id,
            app2_case_status__c as app2_case_status,
            app2_case_page_url__c as app2_case_page_url,
            app2_case_gdrive_url__c as app2_case_gdrive_url,
            app2_account_gdrive_url__c as app2_account_gdrive_url,
            app2_contact_gdrive_url__c as app2_contact_gdrive_url,
            no_prem__c as case_is_not_prem,
            cos_or_consular__c as case_processing_type,
            priority as case_priority,
            owned_by_success__c as case_is_owned_by_success,
            opportunity__c as opportunity_id,
            account_executive__c as account_executive_id,
            active_case,
            intakes_case,
            hold_marker__c as is_on_hold,
            case_age_days
        from
            join_all_objects
    )
select distinct *
from column_renaming