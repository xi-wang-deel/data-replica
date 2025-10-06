-- int_deel_sales_employee_quotas

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'sales_commissions',
    tags = ['hourly']
) }}

with flattened_data as (
    select
        ra.*,
        key_values.key as quota_field,
        key_values.value::string as quota_value,
        key_values.seq as input_id
    from {{ ref('int_captivateiq_quotas_current') }} as ra,
        lateral flatten(input => ra.parsed_captivate_id_meta_data) as key_values
),

months as (
    select distinct
        first_day_of_month,
        last_day_of_month,
        first_day_of_quarter,
        first_day_of_year
    from {{ ref('int_date') }}
    where year >= 2024
),

mapped_quota_data as (
    select
        fd.captivateiq_assumptions_id,
        fd.captivateiq_employee_id,
        fd.sf_user_id,
        fd.payout_currency,
        fd.employee_start_date,
        case
            when cam.field_frequency = 'Annual' then dd.first_day_of_year
            when cam.field_frequency = 'Quarter' then dd.first_day_of_quarter
            else date_trunc(month, dateadd(month, 1 - cam.date_diff_month, fd.quota_end_date))
        end as quota_start_date,
        case
            when cam.field_frequency = 'Month' then last_day(quota_start_date)
            else fd.quota_end_date
        end as quota_end,
        fd.quota_field,
        iff(fd.quota_value = 0, null, fd.quota_value) as quota_value,
        cam.segment,
        cam.field_role_mapping,
        cam.field_frequency,
        cam.quota_frequency,
        fd.quota_end_date,
        cam.field_type,
        cam.field_category,
        cam.sub_category,
        cam.date_diff_month,
        iff(
            cam.field_type = 'Ramping',
            avg(quota_value) over (partition by fd.captivateiq_employee_id, cam.field_type, fd.quota_end_date, cam.field_category, cam.sub_category),
            null
        )
            as average_ramping_per_period, -- average ramping period for each user Quota on each cycle => used to convert the Quota to monthly
        iff(
            cam.field_type = 'Ramping',
            sum(case when quota_value > 0 and quota_value is not null then 1 end)
                over (partition by fd.captivateiq_employee_id, cam.field_type, fd.quota_end_date, cam.field_category, cam.sub_category),
            null
        )
            as ramping_months_per_period, -- number of Months with ramping % for each user quota per period => used to check if there is only a single ramping month in the period
        max(cam.date_diff_month) over (partition by fd.captivateiq_employee_id, cam.field_type, fd.quota_end_date) as number_months_in_period,
        iff(cam.field_type = 'Quota' and cam.field_frequency = 'Month', true, false) as is_month_quota_value --used to remove the ramping from the quota for >monthly quotas


    from flattened_data as fd

        inner join {{ ref('captivateiq_assumptions_mapping') }} as cam
            on fd.quota_field = cam.field_name

        left join months as dd
            on fd.quota_end_date = dd.last_day_of_month

    where quota_start_date >= '2024-01-01' -- only including June 2024 onwards as the data is more accurate
),

pivoted_data as (
    select
        mqd.captivateiq_employee_id,
        mqd.sf_user_id,
        mqd.field_category as quota_category,
        mqd.sub_category as quota_sub_category,
        max(case when mqd.average_ramping_per_period is null then null else mqd.number_months_in_period end) as number_months_in_period,
        coalesce(max(mqd.average_ramping_per_period), 0) as average_ramping_per_period,
        dt.first_day_of_month as quota_month_start_date,
        max(mqd.is_month_quota_value) as is_month_quota_value,
        max(mqd.employee_start_date) as employee_start_date,
        sum(case when mqd.field_type = 'Quota' then mqd.quota_value else 0 end) as total_quota_value,
        max(case when mqd.field_type = 'Weight' then mqd.quota_value else 0 end) as quota_weighting,
        max(case when mqd.field_type = 'Ramping' then mqd.quota_value else 0 end) as quota_ramping,
        max(mqd.ramping_months_per_period) as ramping_months
    from mapped_quota_data as mqd

        left outer join months as dt -- adding all months to quarterly, semi-annual and annual quotas
            on
                mqd.quota_start_date <= dt.first_day_of_month
                and mqd.quota_end >= dt.last_day_of_month
    where employee_start_date <= quota_month_start_date
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['captivateiq_employee_id', 'quota_category', 'quota_sub_category', 'quota_month_start_date']) }}
            as unique_key,
        captivateiq_employee_id,
        sf_user_id,
        quota_category,
        quota_sub_category,
        employee_start_date,
        quota_month_start_date,
        is_month_quota_value,
        average_ramping_per_period as avg_ramping,
        coalesce(number_months_in_period, 0) as months_in_period,
        coalesce(quota_weighting, 0) as monthly_quota_weighting,
        coalesce(quota_ramping, 0) as monthly_quota_ramping,
        coalesce(total_quota_value, 0) as total_quota_value,
        coalesce(
            iff(
                is_month_quota_value or (ramping_months = 1 and monthly_quota_ramping != 0),
                total_quota_value,
                (div0(div0(total_quota_value, avg_ramping), months_in_period) * monthly_quota_ramping)
            ),
            0
        ) as monthly_quota_value

    from pivoted_data
    order by 2, 3, 4, 6
)

select * from final
