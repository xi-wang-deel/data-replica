# stg_api__github_copilot_metrics

{% docs stg_api__github_copilot_metrics__ide_code_completions_editors %}
Array of editor-specific code completion metrics, including editor name, models used, and detailed language-specific statistics. Each editor entry contains models with language breakdowns showing engaged users, code acceptances, suggestions, and line counts for each programming language.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__ide_chat_editors %}
Array of editor-specific chat metrics, including editor name, models used, and chat engagement statistics. Each editor entry contains models with total chats, engaged users, copy events, and insertion events for IDE-based chat interactions.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__ide_chat_engaged_users %}
Total number of unique users who engaged with GitHub Copilot chat functionality within their IDE during the reporting period. This includes users who initiated chat conversations, copied responses, or inserted chat-generated code.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__ide_code_completions_engaged_users %}
Total number of unique users who engaged with GitHub Copilot code completion functionality within their IDE during the reporting period. This includes users who received, accepted, or rejected code suggestions.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__ide_code_completions_languages %}
Array of programming language-specific code completion metrics, showing the number of engaged users for each language. Languages include TypeScript, JavaScript, Python, Go, SQL, YAML, and many others, with counts of users who received code suggestions in each language.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__total_active_users %}
Total number of unique users who were active with GitHub Copilot during the reporting period. This represents the overall user base that had any interaction with Copilot features (code completions, chat, or PR summaries).
{% enddocs %}

{% docs stg_api__github_copilot_metrics__dotcom_pr_engaged_users %}
Total number of unique users who engaged with GitHub Copilot pull request features on GitHub.com during the reporting period. This includes users who created or interacted with AI-generated PR summaries.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__dotcom_chat_engaged_users %}
Total number of unique users who engaged with GitHub Copilot chat functionality on GitHub.com during the reporting period. This includes users who initiated chat conversations directly on the GitHub platform.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__total_engaged_users %}
Total number of unique users who engaged with any GitHub Copilot feature during the reporting period. This is the sum of users who used IDE code completions, IDE chat, GitHub.com chat, or PR features.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__date %}
The date for which the GitHub Copilot metrics were collected. This represents a daily snapshot of Copilot usage and engagement across all features and platforms.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__dotcom_pr_repositories %}
Array of repository-specific pull request metrics, showing which repositories had PR summary activity. Each repository entry contains models used, engaged users, and total PR summaries created for that specific repository.
{% enddocs %}

{% docs stg_api__github_copilot_metrics__dotcom_chat_models %}
Array of model-specific chat metrics for GitHub.com chat functionality, showing which AI models were used, total chats generated, and engaged users for each model during the reporting period.
{% enddocs %}
