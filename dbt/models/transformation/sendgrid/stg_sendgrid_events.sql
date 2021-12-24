{{config({
    "schema": "sendgrd",
    "tags": ["mailing"]
  })
}}

select
    timestamp::timestamp as timestamp,
    email,
    event as event_name,
    sg_event_id as event_id
    from {{ source('sendgrid','event') }}
union
select
    timestamp::timestamp as timestamp,
    email,
    event as event_name,
    sg_event_id as event_id
    from {{ source('sendgrid_events_historical','events') }}









