import requests


form_url = "https://docs.google.com/forms/d/e/1FAIpQLSfckjkGH29obY0FhDznEIRtcTeygr6gGWhzlUHKLOHWYMqq2Q/formResponse"

entry_id_branch_name = 1299351053
entry_id_checkout_duration = 1545772498
entry_id_checkout_response = 24045493
entry_id_lint_duration = 434790217
entry_id_lint_response = 1312285003


def send_form_data(branch_name: str,
                   checkout_duration: int,
                   checkout_response: str,
                   lint_duration: int,
                   lint_response: str):
    form_data = {
        f"entry.{entry_id_branch_name}": branch_name,
        f"entry.{entry_id_checkout_duration}": checkout_duration,
        f"entry.{entry_id_checkout_response}": checkout_response,
        f"entry.{entry_id_lint_duration}": lint_duration,
        f"entry.{entry_id_lint_response}": lint_response,
        }
    response = requests.post(form_url, data=form_data)
    return response.status_code, response.text
