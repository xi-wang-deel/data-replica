select
    case
        when  weekofyear(current_date) % 2 = 0 and dayofweek(current_date) = 3 then true
        else false
end as is_even_week_and_wednesday
