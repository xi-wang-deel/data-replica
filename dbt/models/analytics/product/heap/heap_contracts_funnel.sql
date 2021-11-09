{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["heap"]
)}}

select * from analytics.dbt_product.heap_contracts_funnel

-- -- CREATE CONTRACT MODEL
--     (
--             select
--                 cast(init.session_time as date) as date_x,
--                 'fixed-creation' as action_type,
--                 count(distinct init.user_id) as users_started_creating,
--                 count(distinct general_info.user_id) as users_general_info,
--                 count(distinct payment_details.user_id) as users_payment_details,
--                 count(distinct define_dates.user_id) as users_define_dates,
--                 count(distinct benefits.user_id) as users_benefits,
--                 count(distinct compliance.user_id) as users_create_contract,
--                 0 as users_reviewed,
--                 0 as users_agreed,
--                 0 as users_invited_contractor,
--                 0 as users_submit_invitation
--             from {{source('heap','web_app_app_click_start_fixed_contract')}} as init
--             left join
--                     {{source('heap','web_app_app_click_fixed_general_info_next')}} as general_info
--                     on init.user_id = general_info.user_id
--             left join
--                     {{source('heap','web_app_app_click_fixed_payment_details_next')}} as payment_details
--                         on general_info.user_id = payment_details.user_id
--             left join
--                         {{source('heap','web_app_app_click_fixed_define_dates_next')}} as define_dates
--                         on payment_details.user_id = define_dates.user_id
--             left join
--                         {{source('heap','web_app_app_click_fixed_benefits_extras_next')}} as benefits
--                         on define_dates.user_id = benefits.user_id
--             left join
--                         {{source('heap','web_app_app_click_fixed_compliance_create_contract')}} as compliance
--                         on benefits.user_id = compliance.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)

--         union all

--             (select
--             cast(init.session_time as date) as date_x,
--             'payg-creation' as action_type,
--             count(distinct init.user_id) as users_started_creating,
--             count(distinct general_info.user_id) as users_general_info,
--             count(distinct payment_details.user_id) as users_payment_details,
--             count(distinct define_dates.user_id) as users_define_dates,
--             count(distinct benefits.user_id) as users_benefits,
--             count(distinct compliance.user_id) as users_create_contract,
--             0 as users_reviewed,
--             0 as users_agreed,
--             0 as users_invited_contractor,
--             0 as users_submit_invitation
--             from {{source('heap','web_app_app_click_start_payg_contract')}} as init
--             left join
--                     {{source('heap','web_app_app_click_paye_general_info_next')}} as general_info
--                     on init.user_id = general_info.user_id
--             left join
--                         {{source('heap','web_app_app_click_paye_payment_details_next')}} as payment_details
--                         on general_info.user_id = payment_details.user_id
--             left join
--                         {{source('heap','web_app_app_click_paye_define_dates_next')}} as define_dates
--                         on payment_details.user_id = define_dates.user_id
--             left join
--                         {{source('heap','web_app_app_click_paye_benefits_extras_next')}} as benefits
--                         on define_dates.user_id = benefits.user_id
--             left join
--                         {{source('heap','web_app_app_click_paye_compliance_create_contract')}} as compliance
--                         on benefits.user_id = compliance.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)


--         union all

--             (select
--             cast(init.session_time as date) as date_x,
--             'milestone-creation' as action_type,
--             count(distinct init.user_id) as users_started_creating,
--             count(distinct general_info.user_id) as users_general_info,
--             count(distinct payment_details.user_id) as users_payment_details,
--             0 as users_define_dates,
--             count(distinct benefits.user_id) as users_benefits,
--             count(distinct compliance.user_id) as users_create_contract,
--             0 as users_reviewed,
--             0 as users_agreed,
--             0 as users_invited_contractor,
--             0 as users_submit_invitation
--             from {{source('heap','web_app_app_click_start_milestone_contract')}} as init
--             left join
--                     {{source('heap','web_app_app_click_milestone_general_info_next')}} as general_info
--                     on init.user_id = general_info.user_id
--             left join
--                         {{source('heap','web_app_app_click_milestone_payment_details_next')}} as payment_details
--                         on general_info.user_id = payment_details.user_id
--             left join
--                         {{source('heap','web_app_app_click_milestone_benefits_extras_next')}} as benefits
--                         on payment_details.user_id = benefits.user_id
--             left join
--                         {{source('heap','web_app_app_click_milestone_compliance_create_contract')}} as compliance
--                         on benefits.user_id = compliance.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)


--         union all -- SIGN A CONTRACT MODEL

--             (select
--             cast(review.session_time as date) as date_x,
--             'fixed-client-sign' as action_type,
--             0 as users_started_creating,
--             0 as users_general_info,
--             0 as users_payment_details,
--             0 as users_define_dates,
--             0 as users_benefits,
--             0 as users_create_contract,
--             count(distinct review.user_id) as users_reviewed,
--             count(distinct agree.user_id) as users_agreed,
--             count(distinct invite.user_id) as users_invited_contractor,
--             count(distinct submit.user_id) as users_submit_invitation
--             from {{source('heap','web_app_app_click_fixed_client_review_sign')}} as review
--             left join {{source('heap','web_app_app_click_fixed_client_agree_sign')}} as agree on review.user_id = agree.user_id
--             left join {{source('heap','web_app_app_click_fixed_client_invite_contractor')}} as invite on agree.user_id = invite.user_id
--             left join {{source('heap','web_app_app_click_fixed_client_submit_invitation')}} as submit on invite.user_id = submit.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)

--          union all

--             (select
--             cast(review.session_time as date) as date_x,
--             'payg-client-sign' as action_type,
--             0 as users_started_creating,
--             0 as users_general_info,
--             0 as users_payment_details,
--             0 as users_define_dates,
--             0 as users_benefits,
--             0 as users_create_contract,
--             count(distinct review.user_id) as users_reviewed,
--             count(distinct agree.user_id) as users_agreed,
--             count(distinct invite.user_id) as users_invited_contractor,
--             count(distinct submit.user_id) as users_submit_invitation
--             from {{source('heap','web_app_app_click_paye_client_review_sign')}} as review
--             left join {{source('heap','web_app_app_click_paye_client_agree_sign')}} as agree on review.user_id = agree.user_id
--             left join {{source('heap','web_app_app_click_paye_client_invite_contractor')}} as invite on agree.user_id = invite.user_id
--             left join {{source('heap','web_app_app_click_paye_client_submit_invitation')}} as submit on invite.user_id = submit.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)

--          union all

--             (select
--             cast(review.session_time as date) as date_x,
--             'milestone-client-sign' as action_type,
--             0 as users_started_creating,
--             0 as users_general_info,
--             0 as users_payment_details,
--             0 as users_define_dates,
--             0 as users_benefits,
--             0 as users_create_contract,
--             count(distinct review.user_id) as users_reviewed,
--             count(distinct agree.user_id) as users_agreed,
--             count(distinct invite.user_id) as users_invited_contractor,
--             count(distinct submit.user_id) as users_submit_invitation
--             from {{source('heap','web_app_app_click_milestone_client_review_sign')}} as review
--             left join {{source('heap','web_app_app_click_milestone_client_agree_sign')}} as agree on review.user_id = agree.user_id
--             left join {{source('heap','web_app_app_click_milestone_client_invite_contractor')}} as invite on agree.user_id = invite.user_id
--             left join {{source('heap','web_app_app_click_milestone_client_submit_invitation')}} as submit on invite.user_id = submit.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)

--          union all

--             (select
--             cast(review.session_time as date) as date_x,
--             'fixed-contractor-sign' as action_type,
--             0 as users_started_creating,
--             0 as users_general_info,
--             0 as users_payment_details,
--             0 as users_define_dates,
--             0 as users_benefits,
--             0 as users_create_contract,
--             count(distinct review.user_id) as users_reviewed,
--             count(distinct agree.user_id) as users_agreed,
--             0 as users_invited_contractor,
--             0 as users_submit_invitation
--             from {{source('heap','web_app_app_click_fixed_contractor_review_sign')}} as review
--             left join {{source('heap','web_app_app_click_fixed_contractor_agree_sign')}} as agree on review.user_id = agree.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)

--          union all

--             (select
--             cast(review.session_time as date) as date_x,
--             'payg-contractor-sign' as action_type,
--             0 as users_started_creating,
--             0 as users_general_info,
--             0 as users_payment_details,
--             0 as users_define_dates,
--             0 as users_benefits,
--             0 as users_create_contract,
--             count(distinct review.user_id) as users_reviewed,
--             count(distinct agree.user_id) as users_agreed,
--             0 as users_invited_contractor,
--             0 as users_submit_invitation
--             from {{source('heap','web_app_app_click_paye_contractor_review_sign')}} as review
--             left join {{source('heap','web_app_app_click_paye_contractor_agree_sign')}} as agree on review.user_id = agree.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)

--          union all

--             (select
--             cast(review.session_time as date) as date_x,
--             'milestone-contractor-sign' as action_type,
--             0 as users_started_creating,
--             0 as users_general_info,
--             0 as users_payment_details,
--             0 as users_define_dates,
--             0 as users_benefits,
--             0 as users_create_contract,
--             count(distinct review.user_id) as users_reviewed,
--             count(distinct agree.user_id) as users_agreed,
--             0 as users_invited_contractor,
--             0 as users_submit_invitation
--             from {{source('heap','web_app_app_click_milestone_contractor_review_sign')}} as review
--             left join {{source('heap','web_app_app_click_milestone_contractor_agree_sign')}} as agree on review.user_id = agree.user_id
--             group by 1,2
--             order by 3,4,5,6,7,8,9,10,11,12)