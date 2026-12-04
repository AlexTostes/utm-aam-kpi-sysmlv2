// KPI_Core.sysml
// Shared core: KPI metadata and data-source classification, the ICAO reference KPAs, the UTM and AAM
// system boundaries, and the calculation patterns common to both domains.

package KPI_Taxonomy {
    doc /* Enumerations and metadata used to identify KPIs and to classify the source of their inputs. */
    private import ScalarValues::*;

    enum def Domain { enum UTM; enum AAM; }

    metadata def KPIDefinition {
        doc /* Identifies a calc def as a system-level KPI: its code, domain and measurement construct. */
        attribute code : String;
        attribute domain : Domain;
        attribute measurementConstruct : String;
    }
    metadata def SupportingDiagnosticMetric {
        doc /* Explains why a system-level KPI behaves as observed; not itself a system-level KPI. */
    }

    enum def SourceClass {
        doc /* Where a KPI input exists according to the FAA concepts of operations (experiment E1).
         * NetworkShared: exchanged across the USS Network or the federated service network during operations.
         * ProviderArchived: retained by USSs, PSUs or operators and available on authorized request.
         * InternallyHeld: exists within one operator or provider, with no sharing or archiving requirement.
         * NotAddressed: no corresponding data element in the concept of operations. */
        enum NetworkShared;
        enum ProviderArchived;
        enum InternallyHeld;
        enum NotAddressed;
    }
    enum def InputRole {
        doc /* Principal: the quantity the KPI counts or measures; Supporting: any other input. */
        enum Principal;
        enum Supporting;
    }
    metadata def DataSource {
        doc /* Source class of a data element in the FAA concepts of operations, with the section and printed page. */
        attribute sourceClass : SourceClass;
        attribute conopsRef : String;
    }
    metadata def KPIInputRole {
        doc /* Role of an input in a KPI, on the dependency from the KPI to a data-item attribute. */
        attribute role : InputRole;
    }
}

package ICAO_KPAs {
    doc /* The eleven ICAO ATM reference Key Performance Areas (ICAO Doc 9854 and Doc 9883). */

    concern def AccessAndEquity { doc /* ICAO reference KPA: Access and Equity. */ }
    concern def Capacity { doc /* ICAO reference KPA: Capacity. */ }
    concern def CostEffectiveness { doc /* ICAO reference KPA: Cost Effectiveness. */ }
    concern def Efficiency { doc /* ICAO reference KPA: Efficiency. */ }
    concern def Environment { doc /* ICAO reference KPA: Environment. */ }
    concern def Flexibility { doc /* ICAO reference KPA: Flexibility. */ }
    concern def GlobalInteroperability { doc /* ICAO reference KPA: Global Interoperability. */ }
    concern def Participation { doc /* ICAO reference KPA: ATM Community Participation. */ }
    concern def Predictability { doc /* ICAO reference KPA: Predictability. */ }
    concern def Safety { doc /* ICAO reference KPA: Safety. */ }
    concern def Security { doc /* ICAO reference KPA: Security. */ }
}

package System_Boundaries {
    doc /* System boundaries of the two domains. */

    part def UTMSystem {
        doc /* Based on the FAA UTM ConOps v2.0: traffic-management services, operational coordination,
         * information exchange, service interactions and constraint management that support
         * unmanned operations. Intrinsic aircraft or propulsion characteristics are excluded. */
    }
    part def AAMSystem {
        doc /* Based on the FAA UAM ConOps v2.0: aircraft operations, traffic-management interactions,
         * vertiports, supporting infrastructure and digital services. UAM is treated as the urban
         * subset of AAM. */
    }
}

package KPI_Patterns {
    doc /* Calculation patterns shared by the UTM and AAM KPIs, written once for both domains. */
    private import ScalarValues::*;

    abstract calc def AccommodationRate {
        doc /* Accommodated demand over valid demand in a period and volume, in percent. */
        in accommodated : Natural;
        in validDemand : Natural;
        return rate : Real = accommodated / validDemand * 100;
    }
    abstract calc def TemporalConformanceRate {
        doc /* Completed operations whose actual time deviates from the planned time by no more
         * than the tolerance, over all completed operations, in percent. */
        in withinTolerance : Natural;
        in completed : Natural;
        in toleranceSeconds : Real;
        return rate : Real = withinTolerance / completed * 100;
    }
}
