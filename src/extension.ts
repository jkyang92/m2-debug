// The module 'vscode' contains the VS Code extensibility API
// Import the module and reference it with the alias vscode in your code below
import * as vscode from 'vscode';
import {Macaulay2DebugAdapterDescriptorFactory, Macaulay2DebugAdapterTrackerFactory, Macaulay2DebugConfigurationProvider} from './activation';

// This method is called when your extension is activated
// Your extension is activated the very first time the command is executed
export function activate(context: vscode.ExtensionContext) {

	// Use the console to output diagnostic information (console.log) and errors (console.error)
	// This line of code will only be executed once when your extension is activated
	console.log('Congratulations, your extension "M2-debug" is now active!');

	// The command has been defined in the package.json file
	// Now provide the implementation of the command with registerCommand
	// The commandId parameter must match the command field in package.json
	const disposable = vscode.commands.registerCommand('m2-debug.helloWorld', () => {
		// The code you place here will be executed every time your command is executed
		// Display a message box to the user
		vscode.window.showInformationMessage('Hello World from M2 Debugger!');
	});
	context.subscriptions.push(disposable);

	context.subscriptions.push(vscode.debug.registerDebugConfigurationProvider("m2debug",
	 	new Macaulay2DebugConfigurationProvider()))
	
	context.subscriptions.push(
		vscode.debug.registerDebugAdapterDescriptorFactory("m2debug",
			new Macaulay2DebugAdapterDescriptorFactory()
		)
	)
	context.subscriptions.push(
		vscode.debug.registerDebugAdapterTrackerFactory("m2debug",
			new Macaulay2DebugAdapterTrackerFactory()
		)
	)
	vscode.commands.registerCommand("extension.m2-debug.getProgramName",
		config => {
			return vscode.window.showInputBox({
				placeHolder: "Please enter the name of a Macaulay2 file to debug"
			})
		}
	)
}

// This method is called when your extension is deactivated
export function deactivate() {}
