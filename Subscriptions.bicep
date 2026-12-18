param servicebusNamespaceName string
param topicName string
param subscriptions array = []
param filteredSubscriptions array = []

resource sub 'Microsoft.ServiceBus/namespaces/topics/subscriptions@2022-10-01-preview' = [for i in subscriptions: {
  name: '${servicebusNamespaceName}/${topicName}/${i}'
  properties: {
    lockDuration: 'PT5M' // Default settings for the subscription, adjust as necessary
  }
}]

resource filteredSub 'Microsoft.ServiceBus/namespaces/topics/subscriptions@2022-10-01-preview' = [for item in filteredSubscriptions: {
  name: '${servicebusNamespaceName}/${topicName}/${item.name}'
  properties: {
    lockDuration: 'PT5M'
  }
}]

// Replacing $Default removes the match-all rule that a new subscription receives.
resource filteredRule 'Microsoft.ServiceBus/namespaces/topics/subscriptions/rules@2022-10-01-preview' = [for (item, index) in filteredSubscriptions: {
  parent: filteredSub[index]
  name: '$Default'
  properties: {
    filterType: 'SqlFilter'
    sqlFilter: {
      sqlExpression: item.filter
    }
  }
}]
