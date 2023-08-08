-- dim_contracts_activity.sql

{{ config(
    materialized = 'table',
    schema = 'product',
    tags = ['hourly', 'product']
) }}


select
    a.date,
    c.client_profile_id,
    c.contractor_profile_id,
    c.team_id
from
    {{ ref('dim_date') }} as a
    left join {{ ref('stg_deel_public__contract') }} c
        on {{ dbt_greatest(['c.client_signed_at', 'c.contractor_signed_at']) }} <= a.date  -- 'in_progress' from here onwards
        and (c.completed_at >= a.date or c.completed_at is null)  -- finished or still 'in_progress'
        and c.contract_id > 0
        and (c.client_signed_at is not null and c.contractor_signed_at is not null)  -- contract started
        and (
            (c.status in ('in_progress', 'processing_payment', 'waiting_for_client_payment'))
            or (c.status in ('completed', 'cancelled', 'user_cancelled')
                and c.completed_at is not null)
            )
where
    a.date <= current_date()
order by 1,2
