using '../main.bicep'
 
param prefix = 'iacaz'          // ZMIEŃ na własny prefiks (taki jak $PREFIX)
param environmentName = 'dev'
param appServiceSku = 'B2'
param storageSku = 'Standard_LRS'
param extraTags = {
  owner: 'az'            // własne inicjały
}
