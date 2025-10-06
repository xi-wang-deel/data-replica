--int_zendesk_support_deel__root_ticket_mapping.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

/*
    We don't include issues in this because they can be linked to multiple ZD tickets and therefore can have more than one root ticket id.
 */

with int_ticket_movements as (
    select *
    from {{ ref('int_zendesk_support_deel__ticket_movements') }}
),

final as (
    select distinct
        linked_ticket_id as ticket_id,
        root_ticket_id
    from
        int_ticket_movements
    where linked_ticket_id is not null
)

select *
from final
