/*
 * Ambient Light Sensor device for AsusSMC
 */
DefinitionBlock ("", "SSDT", 2, "UX481", "ALSD", 0x00000000)
{
	External (_SB_.ATKD, DeviceObj)
	External (ALSD, DeviceObj)
	External (ALSD._ALI, MethodObj)
	External (ALSE, UnknownObj)
	External (LHIH, UnknownObj)
	External (LLOW, UnknownObj)

	// The DSDT references these fields but does not define them.
	If (_OSI ("Darwin") && CondRefOf (\ALSE) && CondRefOf (\LHIH) && CondRefOf (\LLOW))
	{
		// Enables ambient light sensor device.
		// Reference: (ALSD)
		ALSE = 0x02

		Method (_SB.ATKD.ALSS, 0, NotSerialized)
		{
			Return (\ALSD._ALI ())
		}

		// ALS Enable - Unimplemented
		// Reference: (WMI, IIA0=0x00050001)
		Method (_SB.ATKD.ALSC, 0, NotSerialized)
		{
		}
	}
}