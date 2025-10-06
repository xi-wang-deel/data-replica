{% macro add_minutes_excluding_weekends(start_date, business_minutes) %}
(
  with input as (
    select
      cast({{ start_date }} as timestamp) as start_ts,
      {{ business_minutes }} as minutes_to_add
  ),
  adjusted_start as (
    select
      -- Push forward if start is Saturday (7) or Sunday (1)
      case
        when dayofweek(start_ts) = 6 then date_trunc('day', dateadd(day, 2, start_ts)) -- Saturday → Monday
        when dayofweek(start_ts) = 0 then date_trunc('day', dateadd(day, 1, start_ts)) -- Sunday → Monday
        else start_ts
      end as current_ts,
      minutes_to_add
    from input
  ),
  calc_days as (
    select
      current_ts,
      minutes_to_add,
      floor(minutes_to_add / 1440) as full_days,
      mod(minutes_to_add, 1440) as remaining_minutes
    from adjusted_start
  ),
  add_weekdays as (
    select
      current_ts,
      remaining_minutes,
      -- Add full weekdays skipping weekends
      dateadd(
        day,
        full_days + 2 * floor((dayofweek(current_ts) - 2 + full_days) / 5),
        current_ts
      ) as intermediate_ts
    from calc_days
  ),
  final_adjust as (
    select
      intermediate_ts,
      -- If final lands on weekend, push to Monday
      case
        when dayofweek(intermediate_ts) = 6 then dateadd(day, 2, intermediate_ts)
        when dayofweek(intermediate_ts) = 0 then dateadd(day, 1, intermediate_ts)
        else intermediate_ts
      end as pre_final_ts,
      remaining_minutes
    from add_weekdays
  )
  select
    dateadd(minute, remaining_minutes, pre_final_ts) as end_date
  from final_adjust
)
{% endmacro %}
