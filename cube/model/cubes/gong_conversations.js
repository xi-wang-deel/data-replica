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
      description: 'Unique key identifier for the conversation',
    },

    conversationId: {
      sql: '"CONVERSATION_ID"',
      type: 'string',
      description: 'Unique identifier for the conversation',
    },

    meetingKey: {
      sql: '"MEETING_KEY"',
      type: 'string',
      description: 'Unique key identifier for the meeting',
    },

    conversationTitle: {
      sql: '"CONVERSATION_TITLE"',
      type: 'string',
      description: 'Title or subject of the conversation',
    },

    conversationStartDate: {
      sql: '"CONVERSATION_START_DATE"',
      type: 'time',
      description: 'Date and time when the conversation started',
    },

    updatedAt: {
      sql: '"UPDATED_AT"',
      type: 'time',
      description: 'Date and time when the conversation was last updated',
    },

    isMeeting: {
      sql: '"IS_MEETING"',
      type: 'boolean',
      description: 'Whether the conversation is a meeting',
    },

    isCall: {
      sql: '"IS_CALL"',
      type: 'boolean',
      description: 'Whether the conversation is a call',
    },

    ownerId: {
      sql: '"OWNER_ID"',
      type: 'string',
      description: 'ID of the conversation owner',
    },

    ownerSalesforceUserId: {
      sql: '"OWNER_SALESFORCE_USER_ID"',
      type: 'string',
      description: 'Salesforce user ID of the conversation owner',
    },

    callLanguage: {
      sql: '"CALL_LANGUAGE"',
      type: 'string',
      description: 'Language used in the call/conversation',
    },

    callDurationMinutes: {
      sql: '"CALL_DURATION_MINUTES"',
      type: 'number',
      description: 'Duration of the call in minutes',
    },

    participantEmailList: {
      sql: '"PARTICIPANT_EMAIL_LIST"',
      type: 'string',
      description: 'Comma-separated list of participant email addresses',
    },

    salesforceUserIdList: {
      sql: '"SALESFORCE_USER_ID_LIST"',
      type: 'string',
      description: 'Comma-separated list of Salesforce user IDs',
    },

    numberOfAttendees: {
      sql: '"NUMBER_OF_ATTENDEES"',
      type: 'number',
      description: 'Total number of attendees in the conversation',
    },

    numberOfDeelAttendees: {
      sql: '"NUMBER_OF_DEEL_ATTENDEES"',
      type: 'number',
      description: 'Number of Deel employees who attended the conversation',
    },

    onlyDeelAttendees: {
      sql: '"ONLY_DEEL_ATTENDEES"',
      type: 'string',
      description: 'Whether the conversation had only Deel attendees',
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