-- int_github_user.sql

{{
  config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
)
}}

with emails as (
    select user_email.user_id,
           lower(user_email.email) email
    from {{ ref('stg_github_deel__github_user_email') }} as user_email
),

bring_email as (
    select
        user.user_id,
        user.login as user_login,
        user.type as user_type,
        user.name as user_name,
        -- where email is missing, try to infer it from
        -- pattern name-surname-deel and convert into
        -- name.surname@deel.com
        case
          when emails.email is null
            and regexp_like(user.login, '^[^-]+-[^-]+-[^-]+$')
          then regexp_replace(lower(user.login), '^([^-]+)-([^-]+)-([^-]+)$', '\\1.\\2@\\3.com')
          else emails.email
        end as user_email,
        user.created_at as user_created_at,
        user.updated_at as user_updated_at
    from {{ ref('stg_github_deel__github_user') }} as user
    left join emails
        on user.user_id = emails.user_id
            and emails.email like '%@deel.com'
),

final as (
    select *
    from bring_email
    -- same user may have multiple emails registered on git, this includes cases
    -- when a user changes their work email, but also cases where user has work
    -- and non-work emails linked. We are already only including @deel.com emails,
    -- however even those can be multiple per user. There were only a few cases like this
    -- for some reason a completely different email attached to a user (i.e. different name and surname)
    -- and another reason 2 emails exactly same, but another one with 'github' suffix. So the logic below
    -- sorts them by length and picks the most similar ones.
    qualify count(*) over (partition by user_id order by abs(len(user_name) - len(user_email))) = 1
)

select *
from final
