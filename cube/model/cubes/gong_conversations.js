cube('GongConversation', {
  sql_table: 'DBT_SALES_SCORECARD.SCORECARD_GONG_CONVERSATIONS',

  dimensions: {
    uniqueKey: {
      sql: '"UNIQUE_KEY"',
      type: 'string',
      primaryKey: true,
    },

    conversationKey: {
      sql: '"CONVERSATION_KEY"',
      type: 'string',
    },

    conversationId: {
      sql: '"CONVERSATION_ID"',
      type: 'string',
    },

    meetingKey: {
      sql: '"MEETING_KEY"',
      type: 'string',
    },

    conversationTitle: {
      sql: '"CONVERSATION_TITLE"',
      type: 'string',
    },

    conversationStartDate: {
      sql: '"CONVERSATION_START_DATE"',
      type: 'time',
    },

    updatedAt: {
      sql: '"UPDATED_AT"',
      type: 'time',
    },

    isMeeting: {
      sql: '"IS_MEETING"',
      type: 'boolean',
    },

    isCall: {
      sql: '"IS_CALL"',
      type: 'boolean',
    },

    ownerId: {
      sql: '"OWNER_ID"',
      type: 'string',
    },

    ownerSalesforceUserId: {
      sql: '"OWNER_SALESFORCE_USER_ID"',
      type: 'string',
    },

    callLanguage: {
      sql: '"CALL_LANGUAGE"',
      type: 'string',
    },

    callDurationMinutes: {
      sql: '"CALL_DURATION_MINUTES"',
      type: 'number',
    },

    participantEmailList: {
      sql: '"PARTICIPANT_EMAIL_LIST"',
      type: 'string',
    },

    salesforceUserIdList: {
      sql: '"SALESFORCE_USER_ID_LIST"',
      type: 'string',
    },

    numberOfAttendees: {
      sql: '"NUMBER_OF_ATTENDEES"',
      type: 'number',
    },

    numberOfDeelAttendees: {
      sql: '"NUMBER_OF_DEEL_ATTENDEES"',
      type: 'number',
    },

    onlyDeelAttendees: {
      sql: '"ONLY_DEEL_ATTENDEES"',
      type: 'string',
    },

    // todo add parameter for time range selection
  },

  measures: {
    count: {
      type: 'count',
      title: 'Gong Conversation Count',
      meta: {
        format: 'number',
      },
      // In Cube.js, drill-down is defined by 'drillMembers'
      drillMembers: [
        conversationId,
        callDurationMinutes,
        callLanguage,
        conversationTitle,
        numberOfAttendees,
        numberOfDeelAttendees,
      ],
    },
  },
});