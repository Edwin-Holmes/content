class CDialogueExit extends CR4HudModuleDialog
{
    public function StartListening() {
        theInput.RegisterListener(this, 'OnHadEnough', 'DialogueExit'); //Listen for key bound to DialogueExit entry in input.settings and go to event
    }

    event OnHadEnough(action : SInputAction) { 
        if(IsPressed(action))
        {
            SeeYa();
        }
    }

    private function SeeYa() {
        var system: CStorySceneSystem = theGame.GetStorySceneSystem();
        var m_guiManager: CR4GuiManager = theGame.GetGuiManager();
        var hud : CR4ScriptedHud; 
        var dialogueModule: CR4HudModuleDialog;
        var index: int;                                         //Dialogue choice to force
        
	    hud = (CR4ScriptedHud)theGame.GetHud();
        dialogueModule = (CR4HudModuleDialog)hud.GetHudModule("DialogModule");

        if (dialogueModule.exitFound) {                        //Check for exit icon in dialogue choices
            index = dialogueModule.lastSetChoices.Size() - 1;  //Get number of dialogue choices -1 as indices start at 0

            // Force bottom dialogue choice using vanilla logic
            system.SendSignal( SSST_Highlight, index ); 
                system.SendSignal( SSST_Accept, index );
		    	    m_guiManager.RequestMouseCursor(false);
		    	    theGame.ForceUIAnalog(false);
        }
    } 

    public function StopListening() {
        theInput.UnregisterListener(this, 'DialogueExit'); //Stop listening for key bound to DialogueExit entry in input.settings
    }
}

@addField(CR4HudModuleDialog)
public var exitFound: bool;             //Did we find an exit icon in lastSetChoices?
@addField(CExplorationStateManager)
private var exitButton: CDialogueExit;  //instance for listeners

@wrapMethod(CR4HudModuleDialog) function OnDialogChoicesSet( choices : array< SSceneChoice >, alternativeUI : bool ) {
    wrappedMethod(choices, alternativeUI);
    FindExit();
}

@addMethod(CR4HudModuleDialog) public function FindExit() {
    var i: int;

    exitFound = false;  //Reset on every check

    for (i = 0; i < lastSetChoices.Size(); i +=1) {                 //Starting at 0; go through entire lastSetChoices; one-by-one
        if (lastSetChoices[i].dialogAction == DialogAction_EXIT) {  //Exit icon found in lastSetChoices
            exitFound = true; 
            break;  
        }  
    }  
}

@wrapMethod(CExplorationStateManager) function SuperStateChanged(stateExiting : name, stateEntering : name) {
    wrappedMethod(stateExiting, stateEntering);

    if (stateExiting == 'Exploration' && stateEntering == 'PlayerDialogScene')
    {
       exitButton = new CDialogueExit in this;
       exitButton.StartListening(); 
    }
    
    if (stateExiting == 'PlayerDialogScene' && stateEntering == 'Exploration')
    {
       exitButton.StopListening();
       delete exitButton;
       exitButton = NULL; 
    }
}