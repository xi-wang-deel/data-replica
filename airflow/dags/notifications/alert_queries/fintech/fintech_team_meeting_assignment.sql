with final as (
    select
        assignment_date,
        '<@' || slack_user_id || '>' as assignees
    from transformation.seeds.fintech_team_meeting_schedule
    where date_trunc(week, assignment_date) = date_trunc(week, current_date)
)

select

'For this weeks team meeting, '|| assignees ||' will be running the icebreaker!' as message

from final
