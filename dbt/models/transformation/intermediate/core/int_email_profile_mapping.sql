-- int_email_profile_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with sf_prospects as (

    select
        a.deel_client_profile_id,
        s.prospect_email,
        to_timestamp_ntz(a.account_user_created_at) as created_at
    from {{ ref('int_salesforce_prospects') }} as s
        left join {{ ref('int_account_users') }} as a
            on s.account_id = a.account_id
    where
        a.deel_client_profile_id is not null
        and s.prospect_email is not null

),

email_ref as (

    select
        p.profile_id,
        p.email,
        hp2.email as hp_email,
        hp.work_email as work_email,
        salesforce.account_user_email,
        to_timestamp_ntz(p.created_at) as created_at
    from {{ ref('int_profile') }} as p
        left join {{ ref('int_hris_profiles') }} as hp
            on p.email = hp.email
        left join {{ ref('int_hris_profiles') }} as hp2
            on p.email = hp2.work_email
        left join {{ ref('int_account_users') }} as salesforce
            on p.profile_id = salesforce.deel_client_profile_id
    where
        p.email is not null
        or salesforce.account_user_email is not null

),

email_profile_union as (

    select
        profile_id,
        email,
        created_at
    from email_ref
    where email is not null
    union all
    select
        profile_id,
        hp_email as email,
        created_at
    from email_ref
    where hp_email is not null
    union all
    select
        profile_id,
        work_email as email,
        created_at
    from email_ref
    where work_email is not null
    union all
    select
        profile_id,
        account_user_email as email,
        created_at
    from email_ref
    where account_user_email is not null
    union all
    select
        deel_client_profile_id as profile_id,
        prospect_email as email,
        created_at
    from sf_prospects

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['profile_id', 'email']) }} as unique_key,
        profile_id,
        email,
        min(created_at) as created_at
    from email_profile_union
    group by all

)

select *
from final
