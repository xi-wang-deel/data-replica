{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["eor"]
) }}
with active_payrolls as (
    select distinct
        d.date,
        p.eor_contract_id
    from {{ ref('eor_payrolls_snapshot') }} as p
    join {{ ref('dim_date') }} as d 
        on d.date between p.start_at and p.ends_at
    where
        p.status in ('completed', 'active')
        and p.deleted_at is null
        and p.eor_contract_id is not null
),

active_eor_contracts as (
    select 
        d.date,
        case
            when d.date = last_day(d.date) and date_trunc('month', d.date) != date_trunc('month', current_date()) then 1
            when d.date = current_date() then 1
            else 0
        end as is_month_last_day_or_now,
        c.contract_id,
        cli.country as client_country,
        ec.employment_country,
        con.name as eor_name,
        eor.company_data['legalCompanyName']::varchar as eor_legal_name,
        case
            when ec.eor_is_affiliate = 'true' then 'affiliate'
            when ec.eor_is_deel = 'true' then 'deel'
            else 'partner'
        end as eor_type,
        case
            when ec.first_deposit_paid_at is null then 'awaiting_deposit'
            when ec.start_date > current_date() then 'start_date_in_future'
            else 'live_employee'
        end as eor_active_type,
        iff(p.eor_contract_id is null, false, true) as is_payroll_active
    from 
        {{ ref('dim_date') }} d
        left join {{ active_snapshot('contract_snapshot') }} c 
            on greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and c.contract_id > 0
            and (
                (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment')  -- finished or still 'in_progress'
                    and c.completed_at is null)  
                or (c.status in ('completed', 'cancelled', 'user_cancelled')
                    and c.completed_at >= d.date)
                )
        left join {{ active_snapshot('profile_snapshot') }} cli
            on c.client_profile_id = cli.profile_id
        left join {{ ref('base_eor_contracts') }} ec
            on ec.contract_id = c.contract_id
        left join {{ active_snapshot('profile_snapshot') }} con
            on c.contractor_profile_id = con.profile_id
        left join {{ active_snapshot('profile_snapshot') }} eor
            on ec.eor_profile_id = eor.profile_id
        left join active_payrolls p
            on p.eor_contract_id = ec.eor_contract_id
            and p.date = d.date
    where 
        d.date <= current_date()
        and c.contract_type = 'eor'
        and c.contract_id > 0
)

select
    date,
    is_month_last_day_or_now,
    contract_id,
    client_country,
    employment_country,
    eor_name,
    eor_type,
    eor_active_type,
    is_payroll_active
from active_eor_contracts
