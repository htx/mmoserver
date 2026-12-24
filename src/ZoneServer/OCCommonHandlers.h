// @NOTE: This is a tmp file for experimentation purposes only. These handlers
// should be placed in a more appropriate service before merging this branch.

#ifndef SRC_ZONESERVER_OCCOMMONHANDLERS_H_
#define SRC_ZONESERVER_OCCOMMONHANDLERS_H_


class Message;
class Object;
class ObjectControllerCmdProperties;
class PlayerObject;

/// This command is used to move items about a structure.
/**
 * This command is invoked by the client to gain a temporary burst of speed.
 *
 * The client enters the message in the following format:
 *   /burstRun
 *
 * @param object The object attempting to burst run.
 * @param target No target is set for this command, this value is always a nullptr.
 * @param message The message from the client requesting this command.
 * @param cmd_properties Contextual information for use during processing this command.
 */
bool HandleBurstRun(Object* object, Object* target, Message* message, ObjectControllerCmdProperties* cmdProperties);

/// The Burst Run of who has eaten for it (docs/FOOD.md).
/**
 * @param cost_less How many percent less it costs.
 * @param rest_less How many percent less he has to rest afterwards.
 * @returns False if he can't run right now, after telling him.
 */
bool burstRunByFood(PlayerObject* player, int cost_less, int rest_less);

#endif  // SRC_ZONESERVER_OCCOMMONHANDLERS_H_
