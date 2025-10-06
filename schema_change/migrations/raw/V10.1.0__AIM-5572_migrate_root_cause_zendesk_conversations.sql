use schema raw.data_science;

create or replace table zendesk_conversations (
    conversation_pii_md5 varchar not null primary key,
    conversation_pii varchar,
    ticket_id varchar not null,
    requester varchar,
    conversation_started_at timestamp_ntz,
    conversation_hashed_at timestamp_ntz not null
)
cluster by (ticket_id);

insert into zendesk_conversations (
    conversation_pii_md5,
    conversation_pii,
    ticket_id,
    requester,
    conversation_started_at,
    conversation_hashed_at
)
select
    conversation_pii_md5,
    null as conversation_pii,
    ticket_id,
    null as requester,
    null as conversation_started_at,
    conversation_hashed_at
from zendesk_ticket_to_conversation_pii_md5_map;
