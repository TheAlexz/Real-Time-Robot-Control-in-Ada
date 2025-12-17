with Ada.Real_Time;       use Ada.Real_Time;
-- Add required sensor and actuator package --
with Webots_API;          use Webots_API;

package Tasks is
  procedure Background;

  -- Define the events
  type EventID is (NoEvent, MoveUp, MoveDown, MoveLeft, MoveRight, Stop, LineDetected, LineCleared);

   -- Protected Object for synchronization
   protected Event is
      entry Wait(id : out EventID);
      procedure Signal(id : in EventID);
   private
      current_id : EventID := NoEvent;
      signalled  : Boolean := False;
   end Event;

private

  --  Define periods and times  --
  Period_Display : Time_Span := Milliseconds(100); 
  Time_Zero      : Time := Clock;
      
  --  Other specifications  --

end Tasks;
