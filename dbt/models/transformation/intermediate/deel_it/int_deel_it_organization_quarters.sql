-- int_deel_it_organization_quarters

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with organizations as (

    select
        id,
        created_date,
        pursuit_started_date,
        contract_signed_date,
        first_order_date
    from {{ ref('int_deel_it_organizations') }}

),

calendar as (

    select
        date_day,
        hofy_quarter_start_date
    from {{ ref('int_deel_it_calender') }}

),

final as (

    select
        organizations.id as organization_id,
        calendar_created.hofy_quarter_start_date as created_quarter,
        calendar_pursuit.hofy_quarter_start_date as pursuit_started_quarter,
        calendar_contract.hofy_quarter_start_date as contract_signed_quarter,
        calendar_first_order.hofy_quarter_start_date as first_order_quarter
    from organizations
        left join calendar as calendar_created
            on organizations.created_date = calendar_created.date_day
        left join calendar as calendar_pursuit
            on organizations.pursuit_started_date = calendar_pursuit.date_day
        left join calendar as calendar_contract
            on organizations.contract_signed_date = calendar_contract.date_day
        left join calendar as calendar_first_order
            on organizations.first_order_date = calendar_first_order.date_day

)

select * from final
