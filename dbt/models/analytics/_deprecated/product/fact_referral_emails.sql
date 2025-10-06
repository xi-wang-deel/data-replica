-- fact_referral_emails

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product", "tags"],
    enabled = false
) }}

select
    sm.email_id,
    sm.email_created_at,
    sm.email_address,
    sm.email_template_name,
    t.subject,
    min(case when e.event_type = 'Send' then e.event_created_at end) as send_timestamp, -- min as we want the first send timestamp per email. This applies for all the aggregations
    min(case when e.event_type = 'Delivery' then e.event_created_at end) as delivery_timestamp,
    min(case when e.event_type = 'Open' then e.event_created_at end) as open_timestamp,
    min(case when e.event_type = 'Click' and e.event_data like '%referral%' then e.event_created_at end) as click_timestamp
from {{ ref('stg_aws_emails') }} as sm
    left join {{ ref('stg_aws_email_events') }} as e on sm.email_id = e.email_id
    left join {{ ref('stg_aws_email_templates') }} as t on sm.email_template_name = t.template_name
where
    t.sendgrid_template_id in
    (
        'd-1f0996a5f9d4493ab69815b97c4f224d', -- CSAT
        'd-14b07db795a24aeb840d54f981d2a59e', -- First Payment
        'd-b175305e5f4e4ae480a029519d5cc237', -- Footer - Your balance withdrawal is processing
        'd-264f54a5b0614d978cfe9dfce225a8a0', -- Footer - Upcoming payment's due
        'd-57aa2caad2ab4ebba1a628ef6e6401f3', -- Footer - New balance available
        'd-07623c94560c4de4b163b418f159163e', -- Footer - Your team member has signed the contract
        'd-25224ddd109f49d6a64cebed8e2511de', -- Deel Advance Approval
        'd-71c9ccb8ffc94b07a7afc6e7ecf5465f', -- Your money is on the way
        'd-26804ff3e4b0497e839b7667bdfdf103' -- Employee agreement signed
    )
    and sm.email_created_at::date >= '2022-07-19' and sm.email_created_at::time >= '10:12'
    and sm.email_address not like '%@%deel.%'
group by 1, 2, 3, 4, 5
