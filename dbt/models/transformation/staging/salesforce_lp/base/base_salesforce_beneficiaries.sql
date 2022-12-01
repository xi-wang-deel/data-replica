-- base_salesforce_beneficiaries.sql
{{ config(materialized="view") }}

with
    stg_salesforce_account as (select * from {{ ref("stg_legalpad_salesforce__account") }}),
    stg_salesforce_contact as (select * from {{ ref("stg_legalpad_salesforce__contact") }}),
    beneficiary_list as (
        select distinct
            stg_salesforce_case.beneficiary_applicant_id__c as beneficiary_id
        from {{ ref("stg_legalpad_salesforce__case") }}
    ),
    customers as (
        select
            beneficiary_list.beneficiary_id,
            stg_salesforce_contact.id as contact_id,
            stg_salesforce_contact.accountid,
            stg_salesforce_contact.name as beneficiary_name,
            stg_salesforce_contact.firstname,
            stg_salesforce_contact.lastname,
            stg_salesforce_contact.phone,
            stg_salesforce_contact.email as beneficiary_email,
            stg_salesforce_contact.title,
            stg_salesforce_contact.mailingstreet,
            stg_salesforce_contact.mailingcity,
            stg_salesforce_contact.mailingstate,
            stg_salesforce_contact.mailingcountry,
            to_date(stg_salesforce_contact.createddate) as beneficiary_createddate
        from beneficiary_list
        left join
            stg_salesforce_contact
            on stg_salesforce_contact.id = beneficiary_list.beneficiary_id
    ),
    account_join as (
        select
            customers.beneficiary_id,
            customers.beneficiary_name,
            customers.firstname,
            customers.lastname,
            customers.beneficiary_email,
            customers.phone,
            customers.contact_id,
            customers.title,
            customers.mailingstreet,
            customers.mailingcity,
            customers.mailingstate,
            customers.mailingcountry,
            customers.accountid,
            stg_salesforce_account.name as account_name,
            stg_salesforce_account.billingcity,
            stg_salesforce_account.billingstate,
            stg_salesforce_account.billingcountry,
            customers.beneficiary_createddate
        from customers
        left join
            stg_salesforce_account on stg_salesforce_account.id = customers.accountid
        order by beneficiary_createddate desc
    )
select distinct *
from account_join