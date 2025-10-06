-- int_email_profile_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with email_ref as (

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
        created_at,
        0 as source_order
    from email_ref
    where email is not null
    union all
    select
        profile_id,
        hp_email as email,
        created_at,
        1 as source_order
    from email_ref
    where hp_email is not null
    union all
    select
        profile_id,
        work_email as email,
        created_at,
        2 as source_order
    from email_ref
    where work_email is not null
    union all
    select
        profile_id,
        account_user_email as email,
        created_at,
        3 as source_order
    from email_ref
    where account_user_email is not null

),

final as (

    select
        profile_id,
        email,
        created_at
    from email_profile_union
    qualify row_number() over (partition by email order by source_order asc, created_at desc) = 1

)

select *
from final
