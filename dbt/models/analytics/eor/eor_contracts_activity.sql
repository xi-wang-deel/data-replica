{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["eor"]
)}}

with active_eor_contracts as (
    select 
        d.date,
        case
            when d.date = last_day(d.date) then 1
            when d.date = current_date() - 1 then 1
            else 0
        end as is_month_last_day_or_now,
        c.id as contract_id,
        cli.country as client_country,
        ec.employment_country,
        con.name as eor_name,
        case
            when ec.eor_is_affiliate = 'true' then 'affiliate'
            when ec.eor_is_deel = 'true' then 'deel'
            else 'partner'
        end as eor_type
    from 
        {{ ref('dim_date') }} d
        left join {{ ref('public_contracts') }} c 
            on greatest(c.client_signed_at, c.contractor_signed_at) <= d.date  -- 'in_progress' from here onwards 
            and (c.completed_at >= d.date or c.completed_at is null)  -- finished or still 'in_progress'
            and c.id > 0
            and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
            and (
                (c.contract_status in ('in_progress', 'processing_payment', 'waiting_for_client_payment'))
                or (c.contract_status in ('completed', 'cancelled', 'user_cancelled') 
                    and c.completed_at is not null)
                )
        left join {{ ref('public_profiles') }} cli
            on c.client_id = cli.id
        left join {{ ref('base_eor_contracts') }} ec
            on ec.contract_id = c.id
        left join {{ ref('public_profiles') }} con
            on con.id = c.contractor_id
    where 
        d.date <= current_date()
        and c.contract_type = 'eor'
        and c.id > 0
        and cli.profile_type is not null
        and con.profile_type is not null
)

select * from active_eor_contracts
