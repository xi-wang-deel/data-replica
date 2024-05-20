-- deel_card_replacement_cards.sql

{{
  config(
    materialized = 'table',
    unique_key = 'replacement_card_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_cards',
    tags = ['hourly']
  )
}}

select
    -- IDs
    replacement_card_id,
    original_card_id,
    virtual_replacement_card_id,
    physical_replacement_card_id,

    -- Strings

    -- Numerics

    -- Booleans

    -- Dates

    -- Timestamps
    physical_replacement_card_offer_rejected_at,
    created_at,
    updated_at,
    deleted_at

    -- Semi-structured data
from {{ ref('int_deel_card_replacement_cards') }}
