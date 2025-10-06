{% macro generate_anomaly_alerts(num_days, std_dev_threshold, alert_type='positive') %}

-- Get mean and standard deviation for % NULL observations for the previous date window from each observed date
with_previous as (
    select
        *,
        avg(observed_metric) over (
            order by observed_date
            rows between {{ num_days }} preceding and 1 preceding
        ) as avg_previous_period,
        stddev(observed_metric) over (
            order by observed_date
            rows between {{ num_days }} preceding and 1 preceding
        ) as stddev_previous_period
    from daily_observations
),

-- Calculate the diff between current value and last X day's mean for each observed date (X being the number of days in
-- the checked window), and the number of standard deviations that equates to
with_calculations as (
    select
        *,
        observed_metric - avg_previous_period as diff_vs_previous_period,
        1.0 * diff_vs_previous_period / nullif(stddev_previous_period, 0) as std_dev_diff_previous_period
    from with_previous
)

-- Raise an alert if difference between yesterday's number of NULL fields exceed the mean of the previous period by the
-- specified number of standard deviations
select
    {% if alert_type == 'positive' %}
        std_dev_diff_previous_period > {{ std_dev_threshold }}
    {% elif alert_type == 'negative' %}
        std_dev_diff_previous_period < {{ std_dev_threshold }}
    {% else %}
        abs(std_dev_diff_previous_period) > {{ std_dev_threshold }}
    {% endif %} as is_anomaly
from with_calculations
where observed_date = current_date - 1

{% endmacro %}
