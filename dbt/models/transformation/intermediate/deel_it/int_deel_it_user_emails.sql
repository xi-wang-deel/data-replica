-- int_deel_it_user_emails

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with ranked_emails as (

    select
        identity_id,
        email_address,
        email_domain,
        email_type,
        row_number() over (
            partition by identity_id, email_type
            order by id desc
        ) as rn
    from {{ ref('stg_deel_it_public__emails') }}
    where email_type in ('work', 'personal')

),

final as (

    select
        identity_id,
        max(
            case
                when email_type = 'work'
                    then email_address
            end
        ) as work_email,
        max(
            case
                when email_type = 'personal'
                    then email_address
            end
        ) as personal_email,
        max(
            case
                when email_type = 'work'
                    then email_domain
            end
        ) as work_email_domain
    from ranked_emails
    where rn = 1
    group by identity_id

)

select *
from final
