-- int_deel_it_organization_user_email_domain

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with user_domains as (

    select
        organization_id,
        work_email_domain
    from {{ ref('int_deel_it_users') }}
    where is_manager = true

),

domain_counts as (

    select
        organization_id,
        work_email_domain,
        count(*) as domain_count
    from user_domains
    group by all

),

ranked_domain_counts as (

    select
        organization_id,
        work_email_domain,
        row_number() over (
            partition by organization_id
            order by domain_count desc
        ) as domain_rank
    from domain_counts

),

final as (

    select
        organization_id,
        work_email_domain as email_domain
    from ranked_domain_counts
    where domain_rank = 1

)

select * from final
