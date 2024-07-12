TABLES = {
    # table_name: unique_key
    "api.zd_ticket_audit": "audit_id, ticket_id",
    "api.zd_ticket_audit_event_history": """audit_id, ticket_id, event_id, chat_index, timestamp, type
    , message, original_message, filename""",
    "api.zd_jira_links": "id",
    "api.zd_metric_events": "id",
}

PLAYVOX_TABLE = {
    # table_name: unique_key
    "api.playvox_users": "_id, platform_type",
    "api.playvox_teams": "_id, platform_type",
    "api.playvox_workloads": "_id, platform_type",
    "api.playvox_evaluations": "_id, platform_type",
    "api.playvox_evaluations_sections": "_id, evaluation_id, platform_type",
    "api.playvox_evaluations_sections_answers": "answer_id, evaluation_id, section_id, question_id, platform_type",
    "api.playvox_evaluations_sections_custom_fields": "_id, section_id, evaluation_id, platform_type",
    "api.playvox_scorecards": "_id, platform_type",
    "api.playvox_scorecards_sections": "_id, scorecard_id, platform_type",
    "api.playvox_scorecards_sections_custom_fields": "_id, scorecard_id, platform_type",
    "api.playvox_scorecards_sections_questions": "scorecard_id, _id, platform_type",
    "api.playvox_scorecards_sections_questions_answers": "scorecard_id, _id, platform_type",
    "api.playvox_assignments": "_id, user_id, platform_type",
    "api.playvox_assignments_skipped": "assignment_id, interaction_id, platform_type, reason",
    "api.playvox_assignments_interactions": "_id, assignment_id, platform_type",
}
