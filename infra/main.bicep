// infra/main.bicep – kompletne środowisko aplikacji webowej
targetScope = 'resourceGroup'
 
@description('Prefiks nazw zasobów: małe litery i cyfry, 3–8 znaków (np. iacaz)')
@minLength(3)
@maxLength(8)
param prefix string
 
@description('Nazwa środowiska')
@allowed([
  'dev'
  'prod'
])
param environmentName string
 
@description('Region wdrożenia – domyślnie region grupy zasobów')
param location string = resourceGroup().location
 
@description('Warstwa cenowa planu App Service')
@allowed([
  'F1'
  'B2'
  'S1'
])
param appServiceSku string = 'B2'
 
@description('Typ replikacji konta magazynu')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
])
param storageSku string = 'Standard_LRS'
 
@description('Dodatkowe tagi dołączane do wszystkich zasobów')
param extraTags object = {}
 
// ---------- zmienne ----------
var suffix = uniqueString(resourceGroup().id)
var baseName = '${prefix}-${environmentName}'
var tags = union({
  environment: environmentName
  project: 'iac-lab'
  managedBy: 'bicep'
}, extraTags)
var alwaysOn = appServiceSku != 'F1'   // warstwa F1 nie obsługuje Always On
 
// ---------- monitorowanie ----------
resource logAnalytics 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'log-${baseName}'
  location: location
  tags: tags
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}
 
resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: 'appi-${baseName}'
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: logAnalytics.id
  }
}
 
// ---------- magazyn (moduł z Zadania 2) ----------
module storage 'modules/storage.bicep' = {
  name: 'storage-${environmentName}'
  params: {
    prefix: 'st${prefix}'
    location: location
    storageSku: storageSku
    tags: tags
  }
}
 
// ---------- App Service ----------
resource plan 'Microsoft.Web/serverfarms@2023-12-01' = {
  name: 'plan-${baseName}'
  location: location
  tags: tags
  kind: 'linux'
  sku: {
    name: appServiceSku
  }
  properties: {
    reserved: true   // wymagane dla planu z systemem Linux
  }
}
 
resource webApp 'Microsoft.Web/sites@2023-12-01' = {
  name: 'app-${baseName}-${suffix}'
  location: location
  tags: tags
  kind: 'app,linux'
  properties: {
    serverFarmId: plan.id
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'PYTHON|3.11'
      alwaysOn: alwaysOn
      minTlsVersion: '1.2'
      scmMinTlsVersion: '1.2'
      ftpsState: 'Disabled'
      http20Enabled: true
      healthCheckPath: '/health'
      appCommandLine: 'gunicorn --bind=0.0.0.0:8000 --timeout 600 app:app'
    }
  }
}
 
// Ustawienia aplikacji jako osobny zasób podrzędny (sites/config 'appsettings').
// Wdrożenie zastępuje CAŁY zbiór ustawień – ustawienia dodane ręcznie zostaną usunięte.
resource appSettings 'Microsoft.Web/sites/config@2023-12-01' = {
  parent: webApp
  name: 'appsettings'
  properties: {
    ENVIRONMENT: environmentName
    APPLICATIONINSIGHTS_CONNECTION_STRING: appInsights.properties.ConnectionString
    STORAGE_ACCOUNT_NAME: storage.outputs.storageAccountName
    SCM_DO_BUILD_DURING_DEPLOYMENT: 'true'
  }
}
 
// ---------- wartości wyjściowe ----------
output webAppName string = webApp.name
output resourceGroupName string = resourceGroup().name
output webAppUrl string = 'https://${webApp.properties.defaultHostName}'
output storageAccountName string = storage.outputs.storageAccountName
output appInsightsName string = appInsights.name
