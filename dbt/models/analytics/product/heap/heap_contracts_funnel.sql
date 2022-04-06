{{ config(
    materialized = "incremental",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["daily", "heap"]
) }}


select
    init.session_time::date as session_date,
    'fixed-creation' as action_type,
    count(distinct init.user_id) as users_started_creating,
    count(distinct general_info.user_id) as users_general_info,
    count(distinct payment_details.user_id) as users_payment_details,
    count(distinct define_dates.user_id) as users_define_dates,
    count(distinct benefits.user_id) as users_benefits,
    count(distinct compliance.user_id) as users_create_contract,
    0 as users_reviewed,
    0 as users_agreed,
    0 as users_invited_contractor,
    0 as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_start_fixed_contract') }} as init
    left join {{ source('heap','web_app_app_click_fixed_general_info_next') }} as general_info
        on init.user_id = general_info.user_id
        and init.session_time::date = general_info.session_time::date
    left join {{ source('heap','web_app_app_click_fixed_payment_details_next') }} as payment_details
        on init.user_id = payment_details.user_id
        and init.session_time::date = payment_details.session_time::date
    left join {{ source('heap','web_app_app_click_fixed_define_dates_next') }} as define_dates
        on init.user_id = define_dates.user_id
        and init.session_time::date = define_dates.session_time::date
    left join {{ source('heap','web_app_app_click_fixed_benefits_extras_next') }} as benefits
        on init.user_id = benefits.user_id
        and init.session_time::date = benefits.session_time::date
    left join {{ source('heap','web_app_app_click_fixed_compliance_create_contract') }} as compliance
        on init.user_id = compliance.user_id
        and init.session_time::date = benefits.session_time::date
{% if is_incremental() %}
where
    init.session_time::date > (select max(session_date) as v from {{ this }})
    and init.session_time::date < current_date()
{% endif %}
group by 1

union all

select
    init.session_time::date as session_date,
    'payg-creation' as action_type,
    count(distinct init.user_id) as users_started_creating,
    count(distinct general_info.user_id) as users_general_info,
    count(distinct payment_details.user_id) as users_payment_details,
    count(distinct define_dates.user_id) as users_define_dates,
    count(distinct benefits.user_id) as users_benefits,
    count(distinct compliance.user_id) as users_create_contract,
    0 as users_reviewed,
    0 as users_agreed,
    0 as users_invited_contractor,
    0 as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_start_payg_contract') }} as init
    left join {{ source('heap','web_app_app_click_paye_general_info_next') }} as general_info
        on init.user_id = general_info.user_id
        and init.session_time::date = general_info.session_time::date
    left join {{ source('heap','web_app_app_click_paye_payment_details_next') }} as payment_details
        on init.user_id = payment_details.user_id
        and init.session_time::date = payment_details.session_time::date
    left join {{ source('heap','web_app_app_click_paye_define_dates_next') }} as define_dates
        on init.user_id = define_dates.user_id
        and init.session_time::date = define_dates.session_time::date
    left join {{ source('heap','web_app_app_click_paye_benefits_extras_next') }} as benefits
        on init.user_id = benefits.user_id
        and init.session_time::date = benefits.session_time::date
    left join {{ source('heap','web_app_app_click_paye_compliance_create_contract') }} as compliance
        on init.user_id = compliance.user_id
        and init.session_time::date = compliance.session_time::date
{% if is_incremental() %}
where
    init.session_time::date > (select max(session_date) as v from {{ this }})
    and init.session_time::date < current_date()
{% endif %}
group by 1

union all

select
    init.session_time::date as session_date,
    'milestone-creation' as action_type,
    count(distinct init.user_id) as users_started_creating,
    count(distinct general_info.user_id) as users_general_info,
    count(distinct payment_details.user_id) as users_payment_details,
    0 as users_define_dates,
    count(distinct benefits.user_id) as users_benefits,
    count(distinct compliance.user_id) as users_create_contract,
    0 as users_reviewed,
    0 as users_agreed,
    0 as users_invited_contractor,
    0 as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_start_milestone_contract') }} as init
    left join {{ source('heap','web_app_app_click_milestone_general_info_next') }} as general_info
        on init.user_id = general_info.user_id
        and init.session_time::date = general_info.session_time::date
    left join {{ source('heap','web_app_app_click_milestone_payment_details_next') }} as payment_details
        on init.user_id = payment_details.user_id
        and init.session_time::date = payment_details.session_time::date
    left join {{ source('heap','web_app_app_click_milestone_benefits_extras_next') }} as benefits
        on init.user_id = benefits.user_id
        and init.session_time::date = benefits.session_time::date
    left join {{ source('heap','web_app_app_click_milestone_compliance_create_contract') }} as compliance
        on init.user_id = compliance.user_id
        and init.session_time::date = compliance.session_time::date
{% if is_incremental() %}
where
    init.session_time::date > (select max(session_date) as v from {{ this }})
    and init.session_time::date < current_date()
{% endif %}
group by 1

union all -- SIGN A CONTRACT MODEL

select
    review.session_time::date as session_date,
    'fixed-client-sign' as action_type,
    0 as users_started_creating,
    0 as users_general_info,
    0 as users_payment_details,
    0 as users_define_dates,
    0 as users_benefits,
    0 as users_create_contract,
    count(distinct review.user_id) as users_reviewed,
    count(distinct agree.user_id) as users_agreed,
    count(distinct invite.user_id) as users_invited_contractor,
    count(distinct submit.user_id) as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_fixed_client_review_sign') }} as review
    left join {{ source('heap','web_app_app_click_fixed_client_agree_sign') }} as agree 
        on review.user_id = agree.user_id
        and review.session_time::date = agree.session_time::date
    left join {{ source('heap','web_app_app_click_fixed_client_invite_contractor') }} as invite 
        on review.user_id = invite.user_id
        and review.session_time::date = invite.session_time::date
    left join {{ source('heap','web_app_app_click_fixed_client_submit_invitation') }} as submit 
        on review.user_id = submit.user_id
        and review.session_time::date = submit.session_time::date
{% if is_incremental() %}
where
    review.session_time::date > (select max(session_date) as v from {{ this }})
    and review.session_time::date < current_date()
{% endif %}
group by 1

union all

select
    review.session_time::date as session_date,
    'payg-client-sign' as action_type,
    0 as users_started_creating,
    0 as users_general_info,
    0 as users_payment_details,
    0 as users_define_dates,
    0 as users_benefits,
    0 as users_create_contract,
    count(distinct review.user_id) as users_reviewed,
    count(distinct agree.user_id) as users_agreed,
    count(distinct invite.user_id) as users_invited_contractor,
    count(distinct submit.user_id) as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_paye_client_review_sign') }} as review
    left join {{ source('heap','web_app_app_click_paye_client_agree_sign') }} as agree 
        on review.user_id = agree.user_id
        and review.session_time::date = agree.session_time::date
    left join {{ source('heap','web_app_app_click_paye_client_invite_contractor') }} as invite 
        on review.user_id = invite.user_id
        and review.session_time::date = invite.session_time::date
    left join {{ source('heap','web_app_app_click_paye_client_submit_invitation') }} as submit 
        on review.user_id = submit.user_id
        and review.session_time::date = submit.session_time::date
{% if is_incremental() %}
where
    review.session_time::date > (select max(session_date) as v from {{ this }})
    and review.session_time::date < current_date()
{% endif %}
group by 1

union all

select
    review.session_time::date as session_date,
    'milestone-client-sign' as action_type,
    0 as users_started_creating,
    0 as users_general_info,
    0 as users_payment_details,
    0 as users_define_dates,
    0 as users_benefits,
    0 as users_create_contract,
    count(distinct review.user_id) as users_reviewed,
    count(distinct agree.user_id) as users_agreed,
    count(distinct invite.user_id) as users_invited_contractor,
    count(distinct submit.user_id) as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_milestone_client_review_sign') }} as review
    left join {{ source('heap','web_app_app_click_milestone_client_agree_sign') }} as agree 
        on review.user_id = agree.user_id
        and review.session_time::date = agree.session_time::date
    left join {{ source('heap','web_app_app_click_milestone_client_invite_contractor') }} as invite 
        on review.user_id = invite.user_id
        and review.session_time::date = invite.session_time::date
    left join {{ source('heap','web_app_app_click_milestone_client_submit_invitation') }} as submit 
        on review.user_id = submit.user_id
        and review.session_time::date = submit.session_time::date
{% if is_incremental() %}
where
    review.session_time::date > (select max(session_date) as v from {{ this }})
    and review.session_time::date < current_date()
{% endif %}
group by 1

union all

select
    review.session_time::date as session_date,
    'fixed-contractor-sign' as action_type,
    0 as users_started_creating,
    0 as users_general_info,
    0 as users_payment_details,
    0 as users_define_dates,
    0 as users_benefits,
    0 as users_create_contract,
    count(distinct review.user_id) as users_reviewed,
    count(distinct agree.user_id) as users_agreed,
    0 as users_invited_contractor,
    0 as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_fixed_contractor_review_sign') }} as review
    left join {{ source('heap','web_app_app_click_fixed_contractor_agree_sign') }} as agree
        on review.user_id = agree.user_id
        and review.session_time::date = agree.session_time::date
{% if is_incremental() %}
where
    review.session_time::date > (select max(session_date) as v from {{ this }})
    and review.session_time::date < current_date()
{% endif %}
group by 1

union all

select
    review.session_time::date as session_date,
    'payg-contractor-sign' as action_type,
    0 as users_started_creating,
    0 as users_general_info,
    0 as users_payment_details,
    0 as users_define_dates,
    0 as users_benefits,
    0 as users_create_contract,
    count(distinct review.user_id) as users_reviewed,
    count(distinct agree.user_id) as users_agreed,
    0 as users_invited_contractor,
    0 as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_paye_contractor_review_sign') }} as review
    left join {{ source('heap','web_app_app_click_paye_contractor_agree_sign') }} as agree
        on review.user_id = agree.user_id
        and review.session_time::date = agree.session_time::date
{% if is_incremental() %}
where
    review.session_time::date > (select max(session_date) as v from {{ this }})
    and review.session_time::date < current_date()
{% endif %}
group by 1

union all 

select
    review.session_time::date as session_date,
    'milestone-contractor-sign' as action_type,
    0 as users_started_creating,
    0 as users_general_info,
    0 as users_payment_details,
    0 as users_define_dates,
    0 as users_benefits,
    0 as users_create_contract,
    count(distinct review.user_id) as users_reviewed,
    count(distinct agree.user_id) as users_agreed,
    0 as users_invited_contractor,
    0 as users_submit_invitation
from 
    {{ source('heap','web_app_app_click_milestone_contractor_review_sign') }} as review
    left join {{ source('heap','web_app_app_click_milestone_contractor_agree_sign') }} as agree 
        on review.user_id = agree.user_id
        and review.session_time::date = agree.session_time::date
{% if is_incremental() %}
where
    review.session_time::date > (select max(session_date) as v from {{ this }})
    and review.session_time::date < current_date()
{% endif %}
group by 1
order by 1, 2 -- noqa: PRS