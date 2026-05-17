import {tmpdir} from 'os';
import * as vscode from 'vscode';

export class Macaulay2DebugConfigurationProvider implements vscode.DebugConfigurationProvider {
    resolveDebugConfiguration(folder: vscode.WorkspaceFolder | undefined, debugConfiguration: vscode.DebugConfiguration, token?: vscode.CancellationToken): vscode.ProviderResult<vscode.DebugConfiguration> {
        vscode.window.showInformationMessage("Resolving Debug Configuration " + debugConfiguration.name + " " + debugConfiguration.type + " " + debugConfiguration.request);
        if(!debugConfiguration.type)
            debugConfiguration.type = "m2debug";
        if(!debugConfiguration.name)
            debugConfiguration.name = "Launch";
        if(!debugConfiguration.request)
            debugConfiguration.request = "launch";
        return debugConfiguration;
    }
}

export class Macaulay2DebugAdapterDescriptorFactory implements vscode.DebugAdapterDescriptorFactory {
    createDebugAdapterDescriptor(session: vscode.DebugSession, executable: vscode.DebugAdapterExecutable | undefined): vscode.ProviderResult<vscode.DebugAdapterDescriptor> {
      	console.log("Creating a debug addapter " + session.workspaceFolder?.uri);

        vscode.window.showInformationMessage("Creating Debug Adapter");
        
        return new vscode.DebugAdapterServer(2500,"localhost");
    }
    dispose (){

    }
}

export class Macaulay2DebugAdapterTracker implements vscode.DebugAdapterTracker {
    onWillStartSession(): void {
        console.log("About To Start");
    }
    onWillReceiveMessage(message: any): void {
        console.log("RECEIVE MESSAGE");
        console.log(message);
    }
    onDidSendMessage(message: any): void {
        console.log("SEND MESSAGE");
        console.log(message);
    }
    onError(error: Error): void {
        console.log("ERROR");
        console.log(error);
    }
}

export class Macaulay2DebugAdapterTrackerFactory implements vscode.DebugAdapterTrackerFactory {
    createDebugAdapterTracker(session: vscode.DebugSession): vscode.ProviderResult<vscode.DebugAdapterTracker> {
        return new Macaulay2DebugAdapterTracker;
    }
}