{{ config(
    materialized = "view",
    schema = "playvox",
    tags = ["playvox"],
) }}

with base as (
    select
        nullif(a.answer_id, '') as answer_id,
        nullif(a.evaluation_id, '') as evaluation_id,
        f.value['_id']::text as feedback_id,
        f.value['value'] as value,
        a.platform as platform
    from
        {{ ref('playvox_evaluations_answers') }} a,
        lateral flatten(parse_json(replace(nullif(a.feedback, ''), 'None', 'null'))) f
    where a.feedback != '[]'
)

select
    b.evaluation_id,
    b.answer_id,
    b.feedback_id,
    v.value::text as value,
    b.platform
from
    base b,
    lateral flatten(b.value) v