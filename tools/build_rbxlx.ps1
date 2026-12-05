param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot),
    [string]$OutputFile = "SkyCoinObby.rbxlx"
)

$ErrorActionPreference = "Stop"

function Escape-CData {
    param([string]$Text)
    return $Text.Replace("]]>", "]]]]><![CDATA[>")
}

function Read-SourceFile {
    param([string]$RelativePath)
    $fullPath = Join-Path $ProjectRoot $RelativePath
    if (-not (Test-Path -LiteralPath $fullPath)) {
        throw "Source file not found: $fullPath"
    }
    return [System.IO.File]::ReadAllText($fullPath, [System.Text.UTF8Encoding]::new($false))
}

$gameConfigSrc = Escape-CData (Read-SourceFile "src\shared\GameConfig.luau")
$remotesSrc = Escape-CData (Read-SourceFile "src\shared\Remotes.luau")
$playerDataSrc = Escape-CData (Read-SourceFile "src\server\PlayerDataManager.luau")
$mapBuilderSrc = Escape-CData (Read-SourceFile "src\server\MapBuilder.luau")
$mechanicsSrc = Escape-CData (Read-SourceFile "src\server\MechanicsController.luau")
$mainServerSrc = Escape-CData (Read-SourceFile "src\server\Main.server.luau")
$hudClientSrc = Escape-CData (Read-SourceFile "src\client\HudController.client.luau")

$rbxlx = @"
<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">
	<External>null</External>
	<External>nil</External>
	<Item class="Workspace" referent="RBX_WORKSPACE">
		<Properties>
			<string name="Name">Workspace</string>
			<bool name="FilteringEnabled">true</bool>
		</Properties>
	</Item>
	<Item class="Lighting" referent="RBX_LIGHTING">
		<Properties>
			<string name="Name">Lighting</string>
			<float name="ClockTime">13.5</float>
			<float name="Brightness">2.2</float>
			<bool name="GlobalShadows">true</bool>
		</Properties>
	</Item>
	<Item class="ReplicatedStorage" referent="RBX_REPLICATEDSTORAGE">
		<Properties>
			<string name="Name">ReplicatedStorage</string>
		</Properties>
		<Item class="Folder" referent="RBX_SHARED_FOLDER">
			<Properties>
				<string name="Name">Shared</string>
			</Properties>
			<Item class="ModuleScript" referent="RBX_GAMECONFIG">
				<Properties>
					<string name="Name">GameConfig</string>
					<ProtectedString name="Source"><![CDATA[$gameConfigSrc]]></ProtectedString>
				</Properties>
			</Item>
			<Item class="ModuleScript" referent="RBX_REMOTES">
				<Properties>
					<string name="Name">Remotes</string>
					<ProtectedString name="Source"><![CDATA[$remotesSrc]]></ProtectedString>
				</Properties>
			</Item>
		</Item>
	</Item>
	<Item class="ServerScriptService" referent="RBX_SERVERSCRIPTSERVICE">
		<Properties>
			<string name="Name">ServerScriptService</string>
		</Properties>
		<Item class="Folder" referent="RBX_SERVER_FOLDER">
			<Properties>
				<string name="Name">Server</string>
			</Properties>
			<Item class="ModuleScript" referent="RBX_PLAYERDATAMANAGER">
				<Properties>
					<string name="Name">PlayerDataManager</string>
					<ProtectedString name="Source"><![CDATA[$playerDataSrc]]></ProtectedString>
				</Properties>
			</Item>
			<Item class="ModuleScript" referent="RBX_MAPBUILDER">
				<Properties>
					<string name="Name">MapBuilder</string>
					<ProtectedString name="Source"><![CDATA[$mapBuilderSrc]]></ProtectedString>
				</Properties>
			</Item>
			<Item class="ModuleScript" referent="RBX_MECHANICSCONTROLLER">
				<Properties>
					<string name="Name">MechanicsController</string>
					<ProtectedString name="Source"><![CDATA[$mechanicsSrc]]></ProtectedString>
				</Properties>
			</Item>
			<Item class="Script" referent="RBX_MAINSERVER">
				<Properties>
					<string name="Name">Main</string>
					<ProtectedString name="Source"><![CDATA[$mainServerSrc]]></ProtectedString>
				</Properties>
			</Item>
		</Item>
	</Item>
	<Item class="StarterPlayer" referent="RBX_STARTERPLAYER">
		<Properties>
			<string name="Name">StarterPlayer</string>
		</Properties>
		<Item class="StarterPlayerScripts" referent="RBX_STARTERPLAYERSCRIPTS">
			<Properties>
				<string name="Name">StarterPlayerScripts</string>
			</Properties>
			<Item class="Folder" referent="RBX_CLIENT_FOLDER">
				<Properties>
					<string name="Name">Client</string>
				</Properties>
				<Item class="LocalScript" referent="RBX_HUDCONTROLLER">
					<Properties>
						<string name="Name">HudController</string>
						<ProtectedString name="Source"><![CDATA[$hudClientSrc]]></ProtectedString>
					</Properties>
				</Item>
			</Item>
		</Item>
	</Item>
</roblox>
"@

$outPath = Join-Path $ProjectRoot $OutputFile
[System.IO.File]::WriteAllText($outPath, $rbxlx, [System.Text.UTF8Encoding]::new($false))
Write-Host "Successfully built Roblox place file: $outPath"
