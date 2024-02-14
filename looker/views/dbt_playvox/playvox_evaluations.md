---

navigation:
  - title: Playvox Evaluations
  - section: 1 - Introduction
  - section: 2 - Tables & Views
  - section: 3 - FAQs
  - section: 4 - Glossary
  - section: 5 - References
  - section: 6 - Contact Information
  - section: 7 - Feedback

---

<html>

<h1> <i><a href="https://deel.cloud.looker.com/explore/zendesk/playvox_evaluations" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Playvox Evaluations</a></i> - User Guide </h1>
<body>

<nav>
    <ul>
        <li><a href="#introduction">1 - Introduction</a></li>
        <li><a href="#explore-tables">2 - Tables & Views</a></li>
        <li><a href="#faqs">3 - Frequently Asked Questions (FAQs)</a></li>
        <li><a href="#glossary">4 - Glossary</a></li>
        <li><a href="#references">5 - References</a></li>
        <li><a href="#contact">6 - Contact Information</a></li>
        <li><a href="#feedback">7 - Feedback and Improvement</a></li>
    </ul>
</nav>



<h2 id="introduction">1 - Introduction:</h2>
<br><u><strong>Description:</strong></u> This model is designed to monitor the performance of customer service agents. After an agent handles a ticket, a reviewer evaluates the interaction using a QA scorecard. The model aggregates the scores and feedback from these evaluations. It tracks the agents' learning curve and performance based on team guidelines, calculating evaluations per scorecard question and evaluation type.
<br><u><strong>Use Case:</strong></u> The primary use case for this model is to track and monitor the learning curve and performance of customer service agents. By evaluating interactions using a QA scorecard, the model provides feedback and scores that help in identifying areas of improvement for individual agents and the team as a whole. This data-driven approach ensures that agents are meeting performance standards and continuously improving their skills.
<br><u><strong>Business Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U03G13AG19N" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>George Portillo</a>
<br><u><strong>Data Owner:</strong></u> <a href="https://letsdeel.slack.com/team/U029CCD9F0R" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>Javier Gamboa</a>

<h2 id="explore-tables">2 - Tables & Views:</h2>
<p><H4><u><strong>Main Table:</strong></u> Evaluations</H4>
<br>-Evaluation ID: Unique identifier for each evaluation.
<br>-Scorecard ID: Identifier for the scorecard used in the evaluation.
<br>-Zendesk Ticket ID: Identifier for the Zendesk ticket associated with the evaluation.
<br>-Jira Issue Key: Identifier for the Jira issue associated with the evaluation.
<br>-Agent: Name of the agent being evaluated.
<br>-Support Team Lead: Current support team lead assigned to the agent.
<br>-POD Affiliation: Current support POD assigned to the agent.
<br>-Team Leader: Name of the team leader.
<br>-Team Name: Current support team name assigned to the agent.
<br>-Evaluator: Name of the evaluator.
<br>-Platform: Playvox domain used for the evaluation.
<br>-Evaluation Link: Link to the Playvox evaluation.
<br>-Workload Name: Name of the workload.
<br>-Deel Department: Indicates if the record is from the deel or deel2 Playvox domain.
<br>-Scorecard Name: Name of the scorecard used in the evaluation.
<br>-Evaluation General Feedback: General feedback from the evaluation.
<br>-Agent Age: Time in months since the agent was created, indicating seniority.
<br>-Points: Evaluation score.
<br>-QA Score: Overall average score for the evaluation.
<br>-Scorecard Goal: Target score for the scorecard.
<br>-Total Errors: Total number of errors in the evaluation.
<br>-Is Goal Achieved: Indicates if the scorecard goal was achieved.
<br>-Is Evaluation Signed: Indicates if the agent agreed to the evaluation.
<br>-Is QA Scorecard: Indicates if the evaluation is a QA scorecard.
<br>-Agent Cohort: Timestamp for the agent's starting day and assignment to a specific cohort.
<br>-Agent Cohort Flag: Flag for the agent's official starting day after 4 weeks of onboarding.
<br>-Agent Cohort Starting Flag: Official starting day for the agent after 4 weeks of onboarding.
<br>-Evaluation Time: Time spent on the evaluation.
<br>-Evaluation Date: Timestamp for the evaluation creation.
<br>-Evaluation Updated Date: Timestamp for the evaluation completion.
<br>-Signed Date: Date when the evaluation was signed by the agent.

<p><H4><u><strong>Joined Table:</strong></u> Questions </H4>
<br>-Question Name: Description of the question.
<br>-Question Remediation Tip: Tip or guidance for remediation related to the question.
<br>-Question Feedback: Feedback associated with the answer to the question.
<br>-Question Comment: Comment related to the answer to the question.
<br>-Question Label: Label for the answer options in the scorecard.
<br>-Question Score: Value of the answer.
<br>-Question Max Score: Maximum possible score for the question.

<p><H4><u><strong>Joined Table:</strong></u> Sections </H4>
<br>-Section Name: Name of the section in the scorecard.
<br>-Section Aggregated Feedback: Aggregated feedback for the section.
<br>-Section Max Score: Maximum possible score for the section in the scorecard.
<br>-Section Overall Score: Overall score for the section.
<br>-Section Performance Percentage: Performance percentage for the section, displayed as a percentage.

<br><p>The tickets details are found in separate sections joined from zendesk tickets model, including information like Team and POD.
</p>
<p><H4><u><strong>Relevant Metrics:</strong></u></H4>
<br>-QA Score: Overall average score for the evaluation.
<br>-Total Errors: Total number of errors in the evaluation.
<br>-Points: Evaluation score.
<br>-Evaluation Time: Time spent on the evaluation.
<br>-Is Goal Achieved: Indicates if the scorecard goal was achieved.
<br>-Is Evaluation Signed: Indicates if the agent agreed to the evaluation.
<br>-Question Score: Value of the answer.
<br>-Question Max Score: Maximum possible score for the question.
<br>-Section Overall Score: Overall score for the section.
<br>-Section Performance Percentage: Performance percentage for the section, displayed as a percentage.
</p>


<h2 id="faqs">3 - Frequently Asked Questions (FAQs):</h2>

<h2 id="glossary">4 - Glossary:</h2>
<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_data_dictionary::data-dictionary/models/zendesk/explores/playvox_evaluations" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Data Dictionary</a> - Only for Users with Explore Access</p>


<h2 id="references">5 - References:</h2>
<p> <a href="https://deel.cloud.looker.com/extensions/marketplace_extension_lookml_diagram::lookml-diagram/playvox_evaluations" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.looker.com" height=16 width=16>Looker Diagram</a> - Only for Users with Explore Access </p>
<p> <a href="https://dbt-docs.srd.deel.tools/#!/overview" target="_blank"><img src="https://avatars.githubusercontent.com/u/77229014?v=4" height=16 width=16>dbt Docs</a> </p>


<h2 id="contact">6 - Contact Information:</h2>
<p> <a href="https://letsdeel.atlassian.net/servicedesk/customer/portal/41" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16>Data Team Service Desk</a> </p>
<a href="https://letsdeel.slack.com/archives/CMESHSQLV" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#deel-data</a>


<h2 id="feedback">7 - Feedback and Improvement:</h2>
<p>We highly value your input and experience as users of our explore. Your feedback on the clarity and usefulness of this document is essential to us. By sharing your thoughts, you play a vital role in shaping the quality of our resources.</p>
<a href="https://letsdeel.slack.com/archives/C02TEJDKLD7" target="_blank"><img src="https://upload.wikimedia.org/wikipedia/commons/d/d5/Slack_icon_2019.svg" height=16 width=16>#data-cx-sync</a>
