import logging;
import from logging { Logger }
import from typing { Optional, List, Dict }
import from jivas.agent.action.interact_action { InteractAction }
import from jivas.agent.action.agent_graph_walker { agent_graph_walker }
import from jivas.agent.memory.interaction_response { SilentInteractionMessage, TextInteractionMessage }
import from jivas.agent.core.agent { Agent }


node SwitchboardResetInteractAction(InteractAction) {
    static has logger:Logger = logging.getLogger(__name__);
    has description:str = "Allows a user to opt-out of their current Resolv location/agent subscription.";
    has switchboard_interact_action: str = "SwitchboardInteractAction";
    has retrieval_interact_action: str = "TypesenseRetrievalInteractAction";

    has anchors: list = [
        "MESSAGE is a request to opt out of this location/agent",
        "MESSAGE is remove me from this agent",
        "MESSAGE is a request to change location"
    ];

    has opt_out_success_directive: str = "You sucessfully left the conversation with {agent_name}. Feel free to select another agent to speak with.";
    has opt_out_failure_directive: str = "Sorry, I couldn't process your request to unsubscribe at this moment. Please try again later.";


    def touch(visitor: agent_graph_walker) -> bool {

        if (intent_action := self.get_agent().get_action(action_label="IntentInteractAction")) {
            return (self.label in visitor.interaction_node.intents);
        }

        return False;
    }

    def execute(visitor: agent_graph_walker) -> None {

        # ensure we omit the standard retrieval action
        visitor.dequeue_action(action_label=self.retrieval_interact_action);

        user_session_id = visitor.frame_node.session_id;

        switchboard_agent_id = visitor.data.get("switchboard_agent_id");

        if (not switchboard_agent_id) {
            self.logger.error(f"Switchboard agent ID not found in visitor.data (expected label: 'switchboard_agent_id'). Cannot process opt-out.");
            visitor.interaction_node.add_directive(self.opt_out_failure_directive);
        } else {

            try {
                switchboard_agent_node = &switchboard_agent_id;
            } except Exception as e {
                self.logger.error(f"Could not get Switchboard Agent node reference for ID '{switchboard_agent_id}': {e}");
                visitor.interaction_node.add_directive(self.opt_out_failure_directive);
            }
        }


        switchboard_interact_action = switchboard_agent_node.get_actions().get(action_label=self.switchboard_interact_action);

        if (not switchboard_interact_action) {
            self.logger.error(f"Subscription Manager Action '{self.switchboard_interact_action}' not found on Switchboard Agent '{switchboard_agent_id}'.");
            visitor.interaction_node.add_directive(self.opt_out_failure_directive);
        }


        removal_success = switchboard_interact_action.remove_user_location_subscription(user_session_id=user_session_id);

        if (removal_success) {
            visitor.interaction_node.add_directive(self.opt_out_success_directive.format(agent_name=self.get_agent().name));
        }
    }
}