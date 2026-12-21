/************************************************************************
 * Stale Invite Notice
 *************************************************************************
 * Copyright (c) 2026 ZenithXI Dev Teams
 *************************************************************************
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see http://www.gnu.org/licenses/
 *************************************************************************
 * Explains a party or alliance invite that LSB refuses because the
 * invitee holds an alliance invite they can no longer answer.
 *
 * An alliance invite can only go to a party leader. LSB stores it on the
 * invitee until they answer it or change areas. If the invitee's party
 * breaks up first (most often a Trust party ending when the Trusts are
 * dismissed), the client drops the prompt without answering, and LSB
 * keeps the invite. Every later invite to that player is then refused
 * with only "You cannot invite that person at this time", and
 * /pcmd leave does nothing because the player is not in a party.
 * Changing areas is the only way to clear it.
 *
 * When an invite packet (0x06E) targets a player in that state, this
 * module tells the inviter and the invitee why it fails and that the
 * invitee must change areas. LSB still handles the packet and refuses
 * the invite as before. An invitee on another map process is not
 * checked, because their state is not visible from here.
 ************************************************************************/
#include "map/entities/char_entity.h"
#include "map/enums/chat_message_type.h"
#include "map/enums/party_kind.h"
#include "map/packets/c2s/0x06e_group_solicit_req.h"
#include "map/packets/s2c/0x017_chat_std.h"
#include "map/utils/moduleutils.h"
#include "map/utils/zoneutils.h"

class StaleInviteNoticeModule : public CPPModule
{
    void OnInit() override
    {
    }

    auto OnIncomingPacket(MapSession* session, CCharEntity* PChar, CBasicPacket& packet) -> bool override
    {
        if (packet.getType() != static_cast<uint16>(GP_CLI_COMMAND_GROUP_SOLICIT_REQ::packetId))
        {
            return false;
        }

        const auto* request = packet.as<GP_CLI_COMMAND_GROUP_SOLICIT_REQ>();

        // Resolve the invitee the same way 0x06e_group_solicit_req.cpp does
        auto* PInvitee = [&]() -> CCharEntity*
        {
            if (request->ActIndex == 0)
            {
                return zoneutils::GetChar(request->UniqueNo);
            }

            CBaseEntity* PEntity = PChar->GetEntity(request->ActIndex, TYPE_PC);
            if (PEntity == nullptr || PEntity->id != request->UniqueNo)
            {
                return nullptr;
            }

            return static_cast<CCharEntity*>(PEntity);
        }();

        // A pending alliance invite needs the invitee to lead a party, so without one it can never be answered
        if (PInvitee == nullptr ||
            PInvitee->InvitePending.entity.UniqueNo == 0 ||
            PInvitee->InvitePending.kind != PartyKind::Alliance ||
            PInvitee->PParty != nullptr)
        {
            return false;
        }

        ShowDebugFmt("Invite from {} to {} is blocked by a stale alliance invite", PChar->getName(), PInvitee->getName());

        PChar->pushPacket<GP_SERV_COMMAND_CHAT_STD>(PChar,
                                                    CHAT_MESSAGE_TYPE::MESSAGE_SYSTEM_1,
                                                    fmt::format("{} has an old alliance invite they can no longer answer, which blocks new invites. Ask them to change areas, then invite again.",
                                                                PInvitee->getName()));

        PInvitee->pushPacket<GP_SERV_COMMAND_CHAT_STD>(PInvitee,
                                                       CHAT_MESSAGE_TYPE::MESSAGE_SYSTEM_1,
                                                       fmt::format("{} tried to invite you, but an old alliance invite you can no longer answer is blocking it. Change areas to clear it.",
                                                                   PChar->getName()));

        return false;
    }
};

REGISTER_CPP_MODULE(StaleInviteNoticeModule);
