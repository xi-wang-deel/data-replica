-- base_legalpad_salesforce_beneficiaries.sql

{{
  config(
    materialized = 'view',
    schema = 'salesforce_legalpad',
    tags = ['hourly', 'legalpad']
  )
}}

with
    stg_salesforce_account as (select * from {{ ref("stg_legalpad_salesforce__account") }}
    ),

    stg_salesforce_contact as (select * from {{ ref("stg_legalpad_salesforce__contact") }}
    ),

    beneficiary_list as (
        select distinct beneficiary_applicant_c as beneficiary_id
        from {{ ref("stg_legalpad_salesforce__case") }}
    ),

    customers as (
        select
            beneficiary_list.beneficiary_id,
            stg_salesforce_contact.contact_id,
            stg_salesforce_contact.account_id,
            stg_salesforce_contact.name as beneficiary_name,
            stg_salesforce_contact.first_name,
            stg_salesforce_contact.last_name,
            stg_salesforce_contact.phone,
            stg_salesforce_contact.email as beneficiary_email,
            stg_salesforce_contact.title,
            stg_salesforce_contact.mailing_street,
            stg_salesforce_contact.mailing_city,
            stg_salesforce_contact.mailing_state,
            stg_salesforce_contact.mailing_country,
            to_date(stg_salesforce_contact.created_date) as beneficiary_created_date
        from beneficiary_list
        left join
            stg_salesforce_contact
            on stg_salesforce_contact.contact_id = beneficiary_list.beneficiary_id
    ),

    account_join as (
        select
            customers.beneficiary_id,
            customers.beneficiary_name,
            customers.first_name,
            customers.last_name,
            customers.beneficiary_email,
            customers.phone,
            customers.contact_id,
            customers.title,
            customers.mailing_street,
            customers.mailing_city,
            customers.mailing_state,
            customers.mailing_country,
            customers.account_id,
            stg_salesforce_account.account_name,
            stg_salesforce_account.billing_city,
            stg_salesforce_account.billing_state,
            stg_salesforce_account.billing_country,
            customers.beneficiary_created_date
        from customers
        left join
            stg_salesforce_account on stg_salesforce_account.account_id = customers.account_id
        order by beneficiary_created_date desc
    )

select distinct *
from account_join