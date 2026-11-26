// infra/modules/storage.bicep – konto magazynu Azure Storage
 
@description('Prefiks nazwy konta: małe litery i cyfry, 3–11 znaków')
@minLength(3)
@maxLength(11)
param prefix string
 
@description('Region wdrożenia – domyślnie region grupy zasobów')
param location string = resourceGroup().location
 
@description('Typ replikacji danych')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
])
param storageSku string = 'Standard_LRS'
 
@description('Tagi zasobu')
param tags object = {}
 
// Nazwa konta: 3–24 znaki, globalnie unikalna, tylko małe litery i cyfry
var storageName = toLower('${prefix}${uniqueString(resourceGroup().id)}')
 
resource stg 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageName
  location: location
  tags: tags
  sku: {
    name: storageSku
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    allowBlobPublicAccess: false
  }
}
 
output storageAccountName string = stg.name
output blobEndpoint string = stg.properties.primaryEndpoints.blob

