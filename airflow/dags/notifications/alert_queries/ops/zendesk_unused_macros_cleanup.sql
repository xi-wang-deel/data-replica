with base as (
select
    macro_id,
    count(*) as total_times_used_last_30_days
from
transformation.stg_zendesk_support.stg_zendesk_support_deel__ticket_macro_reference
where created_at >= dateadd(day, -30, current_date)
group by  1
having total_times_used_last_30_days > 0

),

final as (
select
    m.macro_id,
    m.macro_title,
    m.macro_description,
    m.created_at,
    m.updated_at,
    m.macro_url,
    iff(b.total_times_used_last_30_days is null, true, false) as was_unused_in_last_30_days,
    iff(b.total_times_used_last_30_days is null, 0, b.total_times_used_last_30_days) as total_times_used_in_last_30_days
from
transformation.stg_zendesk_support.stg_zendesk_support_deel__ticket_macro as m
left join base as b
    on m.macro_id = b.macro_id
where m.is_active = true

)

select
    *
from final
order by created_at asc
