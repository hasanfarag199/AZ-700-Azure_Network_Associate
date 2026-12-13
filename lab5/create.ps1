# Dns
# Nat Gateway
$subnet01 = New-AzVirtualNetworkSubnetConfig `
    -Name "subnet01" `
    -AddressPrefix "10.0.1.0/24" 

$vnet01 = New-AzVirtualNetwork `
    -Name "vnet01" `
    -ResourceGroupName az700-rg `
    -Location eastus `
    -AddressPrefix "10.0.0.0/16"
    -Subnet $subnet01

# 2. Create a Standard Static Public IP address
$natpip = New-AzPublicIpAddress `
  -Name "natPip" `
  -ResourceGroupName az700-rg `
  -Location eastus `
  -Sku "Standard" `
  -AllocationMethod "Static" `
  -Zone 1

# 3. Create the NAT Gateway
$natgw = New-AzNatGateway `
    -Name "natGw" ` 
    -ResourceGroupName az700-rg `
    -Location eastus `
    -Sku Standard ` 
    -PublicIpAddress $natpip `
    -Zone 1

Set-AzVirtualNetworkSubnetConfig `
    -Name $subnet01.Name `
    -VirtualNetwork $vnet01 `
    -AddressPrefix $subnet01.AddressPrefix `
    -NatGateway $natgw `
$vnet01 | Set-AzVirtualNetwork

Add-AzVirtualNetworkSubnetConfig `
    -Name "subnet02" `
    -VirtualNetwork $vnet01 `
    -AddressPrefix "10.0.2.0/24" `
    -NatGateway $natgw 
$vnet01 | Set-AzVirtualNetwork

# front door
# Install-Module -Name Az.Cdn -Force
# Import-Module Az.Cdn 
# Register-AzResourceProvider -ProviderNamespace Microsoft.Cdn
$rg = "az700-rg"
$location1 = "eastus"
$location2 = "centralus"
$uniqueName1 = "WebAppContoso01-$(Get-Random -Minimum 1000 -Maximum 9999)"
$uniqueName2 = "WebAppContoso02-$(Get-Random -Minimum 1000 -Maximum 9999)"
# # Create first web app in Central US region.
# $webapp1 = New-AzWebApp `
#     -Name $uniqueName1 `
#     -Location $location2 `
#     -ResourceGroupName $rg `
#     -AppServicePlan myAppServicePlanCentralUS

# # Create second web app in East US region.
# $webapp2 = New-AzWebApp `
#     -Name $uniqueName2 `
#     -Location $location1 `
#     -ResourceGroupName $rg `
#     -AppServicePlan myAppServicePlanEastUS

$fdProfile = New-AzFrontDoorCdnProfile `
    -ResourceGroupName $rg `
    -Name "fdProfile" `
    -Location Global `
    -SkuName Premium_AzureFrontDoor
$fdProfile = Get-AzFrontDoorCdnProfile

$fdEndpoint= New-AzFrontDoorCdnEndpoint `
                -ResourceGroupName $rg `
                -ProfileName $fdProfile.Name `
                -Location Global `
                -EndpointName "fdEndpoint"

$fdHealthProbe = New-AzFrontDoorCdnOriginGroupHealthProbeSettingObject `
                    -ProbePath "/health" `
                    -ProbeRequestType GET `
                    -ProbeIntervalInSecond 30 `
                    -ProbeProtocol Https  
                    
$fdLoadBalancing = New-AzFrontDoorCdnOriginGroupLoadBalancingSettingObject `
                    -SampleSize 4 `
                    -SuccessfulSamplesRequired 2 `
                    -AdditionalLatencyInMillisecond 50 

$fdOriginGroup = New-AzFrontDoorCdnOriginGroup `
    -ResourceGroupName $rg `
    -ProfileName $fdProfile.Name `
    -LoadBalancingSetting $fdLoadBalancing `
    -HealthProbeSetting $fdHealthProbe `
    -OriginGroupName "fdOriginGroup"
    

$Route = New-AzFrontDoorCdnRoute `
    -EndpointName $fdEndpoint.Name `
    -Name defaultroute `
    -ProfileName $fdProfile.Name `
    -ResourceGroupName $rg `
    -ForwardingProtocol MatchRequest `
    -HttpsRedirect Enabled `
    -LinkToDefaultDomain Enabled `
    -OriginGroupId $fdOriginGroup.Id `
    -SupportedProtocol Http,Https

    # New-AzFrontDoorCdnRoute_CreateExpanded: /usr/local/share/powershell/Modules/Az.Cdn/6.2.0/Cdn.Autorest/custom/New-AzFrontDoorCdnRoute.ps1:437
Line |
 437 |          Az.Cdn.internal\New-AzFrontDoorCdnRoute @PSBoundParameters
     |          ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     | Please make sure that the originGroup is created successfully and at least one enabled origin is created under the origin
     | group.

$fd = Get-AzFrontDoorCdnEndpoint `
    -EndpointName $fdEndpoint.Name `
     -ProfileName $fdProfile.Name `  
     -ResourceGroupName $rg   

# $fd.hostname                          
# fdEndpoint-ejg6hxepbycudrcm.z03.azurefd.net
#   $fdEndpoint.HostName
# fdEndpoint-ejg6hxepbycudrcm.z03.azurefd.n


# # Add first web app origin to origin group.
# $origin1 = New-AzFrontDoorCdnOrigin `
#     -OriginGroupName og `
#     -OriginName contoso1 `
#     -ProfileName contosoAFD `
#     -ResourceGroupName myRGFD `
#     -HostName webappcontoso-01.azurewebsites.net `
#     -OriginHostHeader webappcontoso-01.azurewebsites.net `
#     -HttpPort 80 `
#     -HttpsPort 443 `
#     -Priority 1 `
#     -Weight 1000

# # Add second web app origin to origin group.
# $origin2 = New-AzFrontDoorCdnOrigin `
#     -OriginGroupName og `
#     -OriginName contoso2 `
#     -ProfileName contosoAFD `
#     -ResourceGroupName myRGFD `
#     -HostName webappcontoso-02.azurewebsites.net `
#     -OriginHostHeader webappcontoso-02.azurewebsites.net `
#     -HttpPort 80 `
#     -HttpsPort 443 `
#     -Priority 1 `
#     -Weight 1000

https://learn.microsoft.com/en-us/azure/frontdoor/create-front-door-powershell

# add ruleset for redirect if deviceType is mobile

$ddosPlan = New-AzDdosProtectionPlan `
    -ResourceGroupName "az700-rg" `
    -Name "MyDdosProtectionPlan" `
    -Location "uksouth"

$ddosPlan = Get-AzDdosProtectionPlan
$subnet = New-AzVirtualNetworkSubnetConfig -Name default_subnet -AddressPrefix 10.0.1.0/24                                       
$vnet = New-AzVirtualNetwork -Name vnet1 -ResourceGroupName az700-rg -Location uksouth -AddressPrefix 10.0.0.0/16 -Subnet $subnet
$vnet.DdosProtectionPlan = $ddosPlan
$vnet.EnableDdosProtection = $true  
$vnet | Set-AzVirtualNetwork   

$policySetting =  New-AzApplicationGatewayFirewallPolicySetting -Mode "Prevention" -State Enabled -MaxRequestBodySizeInKb 128 -MaxFileUploadInMb 100
# 3. Create the WAF policy (includes default OWASP managed rule set)
$wafPolicy = New-AzApplicationGatewayFirewallPolicy `
    -Name $policyName `
    -ResourceGroupName $rgName `
    -Location $location `
    -PolicySetting $policySetting

$wafPolicy = New-AzFrontDoorWafPolicy -Name "MyWafPolicy" `
    -ResourceGroupName az700-rg `
    -Mode Prevention 
$vnet = Get-AzVirtualNetwork -Name vnet1 -ResourceGroupName az700-rg
$src = New-AzNetworkWatcherConnectionMonitorEndpointObject -AzureVNet -ResourceId $vnet.Id -Name $vnet.Name
$dest = New-AzNetworkWatcherConnectionMonitorEndpointObject -ExternalAddress -Address "8.8.8.8" -Name "googledns"
$tcpProtocol = New-AzNetworkWatcherConnectionMonitorProtocolConfigurationObject -TcpProtocol -Port 443 
$tcpTestConfig = New-AzNetworkWatcherConnectionMonitorTestConfigurationObject -ProtocolConfiguration  $tcpProtocol  -SuccessThresholdChecksFailedPercent 20 -SuccessThresholdRoundTripTimeMs 100 -TestFrequencySec 60 -Name "tcpTest"
$tcpTestGroup = New-AzNetworkWatcherConnectionMonitorTestGroupObject -TestConfiguration $tcpTestConfig -Source $src -Destination $dest  -Name "tcpTestGroup"
Register-AzResourceProvider -ProviderNamespace Microsoft.OperationalInsights
$connmonitor = New-AzNetworkWatcherConnectionMonitor  -NetworkWatcherName "NetworkWatcher_uksouth"  -ResourceGroupName NetworkWatcherRG  -TestGroup $tcpTestGroup -Name "myconnmonitor"


$zone = New-AzDnsZone -Name "contoso.com" -ResourceGroupName "MyResourceGroup"
$zone.NameServers
New-AzDnsRecordSet `
  -Name "www" `
  -RecordType A `
  -ZoneName "contoso.com" `
  -ResourceGroupName "az700-rg" `
  -Ttl 3600 `
  -DnsRecords (New-AzDnsRecordConfig -IPv4Address "203.0.113.10")
nslookup www.contoso.com ns1-09.azure-dns.com
$vnet = Get-AzVirtualNetwork -Name "vnet1" -ResourceGroupName az700-rg
$zone = New-AzPrivateDnsZone -Name az700.internal -ResourceGroupName az700-rg
New-AzPrivateDnsVirtualNetworkLink `
    -ZoneName az700.internal `
    -ResourceGroupName az700-rg `
    -Name "MyVNetLink" `
    -VirtualNetworkId $vnet.Id `
    -EnableRegistration

Install-Module -Name Az.DnsResolver -Force -AllowClobber

$delegation = New-AzDelegation -Name "Microsoft.Network.dnsResolvers" -ServiceName "Microsoft.Network/dnsResolvers"

$inboundSubnet = New-AzVirtualNetworkSubnetConfig -Name "snet-inbound" -AddressPrefix "10.0.0.0/28" -Delegation $delegation
$outboundSubnet = New-AzVirtualNetworkSubnetConfig -Name "snet-outbound" -AddressPrefix "10.0.1.0/28" -Delegation $delegation

# Create the VNet
$vnet = New-AzVirtualNetwork -Name $vnetName -ResourceGroupName az700-rg -Location uksouth `
    -AddressPrefix "10.0.0.0/16" -Subnet $inboundSubnet, $outboundSubnet

# Create the DNS Private Resolver
$resolver = New-AzDnsResolver -Name $resolverName -ResourceGroupName az700-rg -Location uksouth -VirtualNetworkId $vnet.Id

$inIpConfig = New-AzDnsResolverIPConfigurationObject -PrivateIPAllocationMethod Dynamic -SubnetId $vnet.Subnets[0].Id
$inendpoint = New-AzDnsResolverInboundEndpoint -DnsResolverName dns_resolver -Name "in-endpoint" `
    -ResourceGroupName az700-rg -Location uksouth -IpConfiguration $inIpConfig

$outEndpoint = New-AzDnsResolverOutboundEndpoint -DnsResolverName dns_resolver -Name "out-endpoint" `
    -ResourceGroupName az700-rg -Location uksouth -SubnetId $vnet.Subnets[1].Id


# Create the forwarding ruleset bound to the outbound endpoint
$ruleset = New-AzDnsForwardingRuleset -Name "ruleset-onprem" -ResourceGroupName az700-rg `
    -Location uksouth -DnsResolverOutboundEndpoint @(@{id = $outEndpoint.Id})

# Link the ruleset to the VNet (Note: Avoid linking a ruleset back to the resolver's VNet if forwarding to its own inbound endpoint to prevent loops)
New-AzDnsForwardingRulesetVirtualNetworkLink -DnsForwardingRulesetName $ruleset.Name `
    -Name "link-vnet-hub" -ResourceGroupName az700-rg -VirtualNetworkId $vnet.Id

# add rule to destination for the outbound endpoint
 $storageName = "st" + (Get-Random -Minimum 100000 -Maximum 999999)
 $storageAccount = New-AzStorageAccount `
>>   -ResourceGroupName az700-rg `
>>   -Name $storageName `
>>   -Location uksouth `  
>>   -SkuName Standard_LRS `
>>   -Kind StorageV2 `
>>   -MinimumTlsVersion TLS1_2 `
>>   -AllowBlobPublicAccess $false

$PrivateLinkConnection = New-AzPrivateLinkServiceConnection `
    -Name $ConnectionName `
    -PrivateLinkServiceId $StorageAccount.Id `
    -GroupId "blob"

$Vnet = Get-AzVirtualNetwork -Name vnet2 -ResourceGroupName az700-rg

Set-AzStorageAccount
  -ResourceGroupName az700-rg -Name $storageName -PublicNetworkAccess Disabled

$PrivateEndpoint = New-AzPrivateEndpoint `
    -ResourceGroupName az700-rg `
    -Name privateEndpoint01 `
    -Location uksouth `
    -Subnet $Vnet.Subnets[0] `
    -PrivateLinkServiceConnection $privLinkConn

#  Configure Private DNS Integration
$DnsZoneName = "privatelink.blob.core.windows.net"

# Create the Private DNS Zone (skip if it already exists in your RG)
$DnsZone = New-AzPrivateDnsZone -ResourceGroupName $ResourceGroupName -Name $DnsZoneName
$vnet = Get-AzVirtualNetwork -Name vnet2 -ResourceGroupName az700-rg
# Link the DNS Zone to your Virtual Network
New-AzPrivateDnsVirtualNetworkLink `
    -ResourceGroupName $ResourceGroupName `
    -ZoneName $DnsZoneName `
    -Name "link-$VNetName" `
    -VirtualNetworkId $VNet.Id

2. Enable Automatic Record Registration on the Private Endpoint

# Attaching a DNS Zone Group 
# tells Azure to automatically inject and lifecycle-manage the Private Endpoint's
#  private IP A-record inside your DNS zone
# Create the DNS Zone Group to automatically manage the A-record for private endpoint connections to the storage account
$DnsConfig = New-AzPrivateDnsZoneConfig -Name "blob-dns-config" -PrivateDnsZoneId $DnsZone.ResourceId
New-AzPrivateDnsZoneGroup  `
    -ResourceGroupName $ResourceGroupName `
    -PrivateEndpointName $PrivateEndpointName `
    -Name "default" `
    -PrivateDnsZoneConfig $DnsConfig

$endpoints = [System.Collections.Generic.List[string]]::new()
$endpoints.Add("Microsoft.Storage")
$vnet   = Get-AzVirtualNetwork -ResourceGroupName $rgName -Name $vnetName
$subnet = Get-AzVirtualNetworkSubnetConfig -Name $subnetName -VirtualNetwork $vnet
Set-AzVirtualNetworkSubnetConfig `
    -Name $subnetName `
    -VirtualNetwork $vnet `
    -AddressPrefix $subnet.AddressPrefix `
    -ServiceEndpoint $endpoints

$vnet | Set-AzVirtualNetwork