import { EnrollmentsService } from './enrollments.service';
import { CreateEnrollmentDto } from './dto/create-enrollment.dto';
export declare class EnrollmentsController {
    private readonly enrollmentsService;
    constructor(enrollmentsService: EnrollmentsService);
    create(dto: CreateEnrollmentDto): Promise<{
        student: {
            user: {
                id: string;
                username: string;
                email: string;
                password_hash: string;
                full_name: string;
                phone_number: string | null;
                role: import(".prisma/client").$Enums.Role;
                account_state: import(".prisma/client").$Enums.AccountState;
                created_at: Date;
                updated_at: Date;
            };
        } & {
            id: string;
            created_at: Date;
            academic_year_id: string;
            department_id: string;
            student_number: string;
        };
        section: {
            teacher: {
                user: {
                    id: string;
                    username: string;
                    email: string;
                    password_hash: string;
                    full_name: string;
                    phone_number: string | null;
                    role: import(".prisma/client").$Enums.Role;
                    account_state: import(".prisma/client").$Enums.AccountState;
                    created_at: Date;
                    updated_at: Date;
                };
            } & {
                id: string;
                created_at: Date;
                department_id: string;
                employee_number: string;
                teacher_type: import(".prisma/client").$Enums.TeacherType;
            };
            course: {
                id: string;
                course_code: string;
                title: string;
                department_id: string;
                credit_hours: number;
            };
        } & {
            id: string;
            course_id: string;
            semester_id: string;
            teacher_id: string;
            section_type: import(".prisma/client").$Enums.SectionType;
            section_number: string;
        };
    } & {
        id: string;
        student_id: string;
        section_id: string;
        enrolled_at: Date;
    }>;
    findAll(sectionId?: string, studentId?: string): Promise<({
        student: {
            user: {
                id: string;
                username: string;
                email: string;
                password_hash: string;
                full_name: string;
                phone_number: string | null;
                role: import(".prisma/client").$Enums.Role;
                account_state: import(".prisma/client").$Enums.AccountState;
                created_at: Date;
                updated_at: Date;
            };
            department: {
                id: string;
                created_at: Date;
                name: string;
                is_active: boolean;
                code: string;
            };
        } & {
            id: string;
            created_at: Date;
            academic_year_id: string;
            department_id: string;
            student_number: string;
        };
        section: {
            teacher: {
                user: {
                    id: string;
                    username: string;
                    email: string;
                    password_hash: string;
                    full_name: string;
                    phone_number: string | null;
                    role: import(".prisma/client").$Enums.Role;
                    account_state: import(".prisma/client").$Enums.AccountState;
                    created_at: Date;
                    updated_at: Date;
                };
            } & {
                id: string;
                created_at: Date;
                department_id: string;
                employee_number: string;
                teacher_type: import(".prisma/client").$Enums.TeacherType;
            };
            semester: {
                id: string;
                academic_year_id: string;
                semester_type: import(".prisma/client").$Enums.SemesterType;
                is_active: boolean;
            };
            course: {
                id: string;
                course_code: string;
                title: string;
                department_id: string;
                credit_hours: number;
            };
            sessions: ({
                attendances: {
                    id: string;
                    student_id: string;
                    session_id: string;
                    attendance_state: import(".prisma/client").$Enums.AttendanceState;
                    attendance_method: import(".prisma/client").$Enums.AttendanceMethod;
                    marked_at: Date;
                }[];
            } & {
                id: string;
                section_id: string;
                delegate_id: string;
                session_state: import(".prisma/client").$Enums.SessionState;
                opened_at: Date | null;
                closed_at: Date | null;
                synced_at: Date | null;
            })[];
        } & {
            id: string;
            course_id: string;
            semester_id: string;
            teacher_id: string;
            section_type: import(".prisma/client").$Enums.SectionType;
            section_number: string;
        };
    } & {
        id: string;
        student_id: string;
        section_id: string;
        enrolled_at: Date;
    })[]>;
    delete(id: string): Promise<{
        message: string;
    }>;
}
