-- dim_csat_sub_flows.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    prt.product_review_id,
    count(case when prt.topic = 'ONBOARDING_SET_A_WITHDRAWAL_METHOD' and fcr.rating = 'bad' then prt.product_review_id end)
        as onboarding_set_a_withdrawal_method_bad_rating,
    count(case when prt.topic = 'ONBOARDING_SIGN_UP_TO_DEEL' and fcr.rating = 'bad' then prt.product_review_id end)
        as onboarding_sign_up_to_deel_bad_rating,
    count(case when prt.topic = 'ONBOARDING_UPLOAD_COMPLIANCE_DOCUMENTS' and fcr.rating = 'bad' then prt.product_review_id end)
        as onboarding_upload_compliance_documents_bad_rating,
    count(case when prt.topic = 'ONBOARDING_VERIFY_YOUR_IDENTITY' and fcr.rating = 'bad' then prt.product_review_id end)
        as onboarding_verify_your_identity_bad_rating,
    count(case when prt.topic = 'ONBOARDING_SIGN_YOUR_CONTRACT' and fcr.rating = 'bad' then prt.product_review_id end)
        as onboarding_sign_your_contract_bad_rating,
    count(case when prt.topic = 'OTHER' and fcr.rating = 'bad' then prt.product_review_id end) as other_bad_rating,
    count(case when prt.topic = 'ONBOARDING_SET_A_WITHDRAWAL_METHOD' and fcr.rating = 'neutral' then prt.product_review_id end)
        as onboarding_set_a_withdrawal_method_neutral_rating,
    count(case when prt.topic = 'ONBOARDING_SIGN_UP_TO_DEEL' and fcr.rating = 'neutral' then prt.product_review_id end)
        as onboarding_sign_up_to_deel_neutral_rating,
    count(case when prt.topic = 'ONBOARDING_UPLOAD_COMPLIANCE_DOCUMENTS' and fcr.rating = 'neutral' then prt.product_review_id end)
        as onboarding_upload_compliance_documents_neutral_rating,
    count(case when prt.topic = 'ONBOARDING_VERIFY_YOUR_IDENTITY' and fcr.rating = 'neutral' then prt.product_review_id end)
        as onboarding_verify_your_identity_neutral_rating,
    count(case when prt.topic = 'ONBOARDING_SIGN_YOUR_CONTRACT' and fcr.rating = 'neutral' then prt.product_review_id end)
        as onboarding_sign_your_contract_neutral_rating,
    count(case when prt.topic = 'OTHER' and fcr.rating = 'neutral' then prt.product_review_id end) as other_neutral_rating
from {{ source('deel_public', 'product_review_topics') }} as prt
    left join {{ ref('fact_csat_ratings') }} as fcr on prt.product_review_id = fcr.review_id
group by prt.product_review_id
