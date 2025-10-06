# stg_github_stream__branches

{% docs stg_github_stream__branches__id %}
The GitHub GraphQL node ID for the branch. This is GitHub's internal identifier for the branch object.
{% enddocs %}

{% docs stg_github_stream__branches__name %}
The name of the branch (e.g., 'main', 'develop', 'feature/new-feature'). This is the human-readable branch identifier.
{% enddocs %}

{% docs stg_github_stream__branches__prefix %}
The Git reference prefix for this branch. Typically 'refs/heads/' for regular branches.
{% enddocs %}

{% docs stg_github_stream__branches__target %}
JSON object containing information about the target commit that this branch points to. Includes the commit SHA and other commit details.
{% enddocs %}

{% docs stg_github_stream__branches__branchprotectionrule %}
JSON object containing information about branch protection rules applied to this branch. Includes settings like required status checks, required reviews, etc.
{% enddocs %}

{% docs stg_github_stream__branches__refupdaterule %}
JSON object containing information about ref update rules for this branch. Controls how the branch can be updated and by whom.
{% enddocs %}

{% docs stg_github_stream__branches__repository %}
JSON object containing information about the repository where this branch exists. Includes repository ID and name.
{% enddocs %}
