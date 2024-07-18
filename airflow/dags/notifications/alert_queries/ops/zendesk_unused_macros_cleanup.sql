with base as (
select
    macro_id,
    count(*) as total_times_used_last_30_days
from
raw.zendesk_support.ticket_macro_reference
where created >= dateadd(day, -30, current_date)
group by  1
having total_times_used_last_30_days > 0

),

final as (
select
    m.id as macro_id,
    m.title as macro_title,
    m.description as macro_description,
    m.created_at,
    m.updated_at,
    m.url as macro_url,
    iff(b.total_times_used_last_30_days is null, true, false) as was_unused_in_last_30_days,
    iff(b.total_times_used_last_30_days is null, 0, b.total_times_used_last_30_days) as total_times_used_in_last_30_days
from
raw.zendesk_support.macro as m
left join base as b
    on m.id = b.macro_id
where m.active = true

)

select
    *
from final
order by was_unused_in_last_30_days descreated_at) = current_date()-1
order by created_at asc