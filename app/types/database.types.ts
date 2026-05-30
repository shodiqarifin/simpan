export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type Database = {
  public: {
    Tables: {
      classes: {
        Row: {
          created_at: string | null
          grade: number
          id: string
          name: string
          school_id: string
          teacher_id: string | null
        }
        Insert: {
          created_at?: string | null
          grade: number
          id?: string
          name: string
          school_id: string
          teacher_id?: string | null
        }
        Update: {
          created_at?: string | null
          grade?: number
          id?: string
          name?: string
          school_id?: string
          teacher_id?: string | null
        }
        Relationships: []
      }
      parent_students: {
        Row: { id: string; student_id: string; user_id: string | null }
        Insert: { id?: string; student_id: string; user_id?: string | null }
        Update: { id?: string; student_id?: string; user_id?: string | null }
        Relationships: []
      }
      schools: {
        Row: { address: string | null; created_at: string | null; founded_year: string | null; id: string; name: string }
        Insert: { address?: string | null; created_at?: string | null; founded_year?: string | null; id?: string; name: string }
        Update: { address?: string | null; created_at?: string | null; founded_year?: string | null; id?: string; name?: string }
        Relationships: []
      }
      students: {
        Row: {
          access_code: string | null
          balance: number
          class_id: string | null
          created_at: string | null
          full_name: string
          id: string
          last_transaction_date: string | null
          nis: string
          school_id: string
        }
        Insert: {
          access_code?: string | null
          balance?: number
          class_id?: string | null
          created_at?: string | null
          full_name: string
          id?: string
          last_transaction_date?: string | null
          nis: string
          school_id: string
        }
        Update: {
          access_code?: string | null
          balance?: number
          class_id?: string | null
          created_at?: string | null
          full_name?: string
          id?: string
          last_transaction_date?: string | null
          nis?: string
          school_id?: string
        }
        Relationships: []
      }
      teacher_classes: {
        Row: { class_id: string; id: string; user_id: string }
        Insert: { class_id: string; id?: string; user_id: string }
        Update: { class_id?: string; id?: string; user_id?: string }
        Relationships: []
      }
      transactions: {
        Row: {
          amount: number
          balance_after: number
          created_at: string | null
          id: string
          note: string | null
          recorded_by: string
          school_id: string
          student_id: string
          transaction_date: string
          type: string
        }
        Insert: {
          amount: number
          balance_after: number
          created_at?: string | null
          id?: string
          note?: string | null
          recorded_by: string
          school_id: string
          student_id: string
          transaction_date: string
          type: string
        }
        Update: {
          amount?: number
          balance_after?: number
          created_at?: string | null
          id?: string
          note?: string | null
          recorded_by?: string
          school_id?: string
          student_id?: string
          transaction_date?: string
          type?: string
        }
        Relationships: []
      }
      users: {
        Row: { created_at: string | null; full_name: string; id: string; role: string; school_id: string | null }
        Insert: { created_at?: string | null; full_name: string; id: string; role: string; school_id?: string | null }
        Update: { created_at?: string | null; full_name?: string; id?: string; role?: string; school_id?: string | null }
        Relationships: []
      }
    }
    Views: { [_ in never]: never }
    Functions: {
      create_school_user: { Args: { p_email: string; p_full_name: string; p_password: string; p_role: string }; Returns: string }
      get_student_by_code: { Args: { p_code: string }; Returns: { balance: number; class_id: string; full_name: string; id: string; nis: string; txs: { id: string; type: string; amount: number; balance_after: number; transaction_date: string; note: string | null }[] }[] }
      my_role: { Args: Record<never, never>; Returns: string }
      my_school_id: { Args: Record<never, never>; Returns: string }
      record_transaction: { Args: { p_amount: number; p_note?: string; p_student_id: string; p_transaction_date?: string; p_type: string }; Returns: { amount: number; balance_after: number; created_at: string | null; id: string; note: string | null; recorded_by: string; school_id: string; student_id: string; transaction_date: string; type: string } }
      regenerate_access_code: { Args: { p_student_id: string }; Returns: string }
    }
    Enums: { [_ in never]: never }
    CompositeTypes: { [_ in never]: never }
  }
}
