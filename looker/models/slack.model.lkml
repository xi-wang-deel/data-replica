connection: "snowflake_analytics"

# Standard includes

include: "../views/dbt_slack/base/slack_deel__gtm_fast_lane_requests.view.lkml"
include: "../views/dbt_slack/base/slack_deel__onboarding_fast_lane_requests.view.lkml"
include: "../views/dbt_slack/base/slack_deel__financial_doc_requests.view.lkml"
include: "../views/dbt_slack/base/slack_deel__support_zd_issue_reporting.view.lkml"
include: "../views/dbt_slack/base/slack_deel__support_fast_lane_requests.view.lkml"
include: "../views/dbt_slack/base/slack_deel__ops_urgent_requests.view.lkml"
include: "../views/dbt_slack/refined/+slack_deel__ops_urgent_requests.view.lkml"


################
#---EXPLORES---#
################
explore: slack_deel__gtm_fast_lane_requests {
  label: "GTM Fast Lane Requests"
  view_label: "» GMT Fast Lane Requests"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_slack/explore_gtm_fast_lane_requests.md"
  }

explore: slack_deel__onboarding_fast_lane_requests {
  label: "Onboarding Fast Lane Requests"
  view_label: "» Onboarding Fast Lane Requests"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_slack/explore_onboarding_fast_lane_requests.md"
}

explore: slack_deel__financial_doc_requests {
  label: "Financial Doc Requests"
  view_label: "» Financial Doc Requests"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_slack/explore_financial_doc_requests.md"
}

explore: slack_deel__support_zd_issue_reporting {
  label: "Support Zendesk Issue Reporting"
  view_label: "» Support Zendesk Issue Reporting"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_slack/explore_support_zd_issue_reporting.md"
}

explore: slack_deel__support_fast_lane_requests {
  label: "Support Fast Lane Requests"
  view_label: "» Support Fast Lane Requests"
  description: "https://deel.cloud.looker.com/projects/deel/documents/looker/views/dbt_slack/explore_support_fast_lane_requests.md"
}

explore: slack_deel__ops_urgent_requests {
  label: "OPS Urgent Requests"
  view_label: "» OPS Urgent Requests"
  }
