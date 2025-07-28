-- stg_hofy_s3__salesforce_users

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy']
  )
}}

with final as (

    select
        "Id" as id,
        "Name" as name,
        "Title" as title,
        "Department" as department,
        "Email" as email,
        "Owned_Accounts__c" as owned_accounts,
        "Sales_Team__c" as sales_team

    from {{ source('hofy_s3', 'salesforce_user') }}

)

select *
from final
