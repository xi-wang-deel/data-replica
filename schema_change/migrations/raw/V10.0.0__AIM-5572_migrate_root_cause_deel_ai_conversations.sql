use schema raw.data_science;

create or replace table deel_ai_conversations (
    conversation_pii_md5 varchar not null primary key,
    conversation_pii varchar,
    deel_ai_conversation_id varchar not null,
    requester varchar,
    conversation_started_at timestamp_ntz,
    conversation_hashed_at timestamp_ntz not null
)
cluster by (deel_ai_conversation_id);

insert into deel_ai_conversations (
    conversation_pii_md5,
    conversation_pii,
    deel_ai_conversation_id,
    requester,
    conversation_started_at,
    conversation_hashed_at
)
select
    conversation_pii_md5,
    null as conversation_pii,
    deel_ai_conversation_id,
    null as requester,
    null as conversation_started_at,
    conversation_hashed_at
from deel_ai_conversation_to_conversation_pii_md5_map;
