{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sorted_public',
    tags = ['sorted','daily']
  )
}}


with date_base as (

    select
        date,
        case
            when date = last_day(date) and date_trunc('month', date) != date_trunc('month', current_date()) then 1
            when date = current_date() then 1
            else 0
        end as is_month_last_day_or_now

    from {{ ref('dim_date') }}
    where date <= current_date()

),

de_ic_contracts as (

    select
        c.contract_id,
        c.created_at as contract_created_at

    from {{ ref('stg_deel_public__contract') }} as c

        left join {{ ref('dim_profile') }} as p
            on c.contractor_profile_id = p.profile_id

    where
        p.tax_residence_country = 'DE'
        and c.contract_type in ('payg_milestones', 'ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks')

),

tax_registration as (

    select
        tr.tax_registration_id,
        tr.tax_registration_country,
        tr.created_at as tax_registration_created_at,
        tr.reported_date as tax_registration_submitted_at

    from {{ ref('stg_sorted_public__tax_registration') }} as tr

    where tr.tax_registration_country = 'DE'

),

de_last_90_days as (

    select
        d.date,
        sum(count(distinct c.contract_id))
            over (order by d.date asc rows between 89 preceding and current row)
            as ic_de_contracts_created_in_past_90_days,
        sum(count(distinct tr.tax_registration_id))
            over (order by d.date asc rows between 89 preceding and current row)
            as de_forms_created_in_past_90_days,
        sum(count(distinct tr2.tax_registration_id))
            over (order by d.date asc rows between 89 preceding and current row)
            as de_forms_submitted_in_past_90_days

    from date_base as d

        left join de_ic_contracts as c
            on d.date = date(c.contract_created_at)

        left join tax_registration as tr
            on d.date = date(tr.tax_registration_created_at)

        left join tax_registration as tr2
            on d.date = date(tr2.tax_registration_submitted_at)

    group by 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['c.contract_id', 'd.date', 'tr.tax_registration_id', 'tr2.tax_registration_id']) }} as unique_key,
        d.date,
        d.is_month_last_day_or_now,
        c.contract_id as id_contract_created,
        c.contract_created_at,
        dld.ic_de_contracts_created_in_past_90_days,
        tr.tax_registration_id as id_tax_registration_created,
        tr.tax_registration_created_at,
        dld.de_forms_created_in_past_90_days,
        tr2.tax_registration_id as id_tax_registration_submitted,
        tr2.tax_registration_submitted_at,
        dld.de_forms_submitted_in_past_90_days

    from date_base as d

        left join de_ic_contracts as c
            on d.date = date(c.contract_created_at)

        left join tax_registration as tr
            on d.date = date(tr.tax_registration_created_at)

        left join tax_registration as tr2
            on d.date = date(tr2.tax_registration_submitted_at)

        left join de_last_90_days as dld
            on d.date = dld.date
)

select *
from final

order by 1 desc
