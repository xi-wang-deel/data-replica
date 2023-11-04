{{ config(
    materialized = "view",
    schema = "playvox",
    tags = ["playvox"],
) }}

with base as (
    select
        f.value['_id']::text as feedback_id,
        a.answer_id,
        a.scorecard_id,
        f.value['label']::text as label,
        f.value['required']::boolean as required,
        f.value['type']::text as type,
        f.value['options'] as options,
        a.platform as platform
    from
        {{ ref('playvox_api__scorecards_answers') }} as a,
        lateral flatten(a.feedback) as f
    where
        a.feedback != parse_json('[]')
)

select
    b.feedback_id,
    o.value['_id']::text as option_id,
    b.answer_id,
    b.scorecard_id,
    b.label,
    b.required,
    b.type,
    o.value['value']::text as value,
    b.platform
from
    base as b,
    lateral flatten(b.options) as o
